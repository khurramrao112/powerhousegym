import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/member.dart';
import '../utils/helpers.dart';

/// Single source of truth for the whole app (Provider + local storage).
class GymStore extends ChangeNotifier {
  final List<Member> _members = [];
  bool _dark = false;
  bool _onboarded = false;
  SharedPreferences? _prefs;
  int _idCounter = 0;

  List<Member> get members => List.unmodifiable(_members);
  bool get dark => _dark;
  bool get onboarded => _onboarded;

  // ---------- Summary numbers for the dashboard ----------
  int get activeCount => _members.where((m) => m.isActive).length;
  int get expiringSoonCount => _members.where((m) => m.expiringSoon).length;
  int get unpaidCount => _members.where((m) => !m.paid).length;
  int get todayCheckIns => _members.where((m) => m.checkedInToday).length;
  int get revenue =>
      _members.where((m) => m.paid).fold(0, (sum, m) => sum + m.fee);

  // ---------- Load / save ----------
  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _dark = _prefs!.getBool('dark') ?? false;
    _onboarded = _prefs!.getBool('onboarded') ?? false;
    final raw = _prefs!.getString('members');
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _members
          ..clear()
          ..addAll(list
              .map((e) => Member.fromJson(Map<String, dynamic>.from(e as Map))));
      } catch (_) {
        _members.clear();
      }
    }
  }

  void _commit() {
    final p = _prefs;
    if (p != null) {
      p.setString(
          'members', jsonEncode(_members.map((m) => m.toJson()).toList()));
      p.setBool('dark', _dark);
      p.setBool('onboarded', _onboarded);
    }
    notifyListeners();
  }

  // ---------- Members ----------
  String newId() => '${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}';

  Member? byId(String id) {
    for (final m in _members) {
      if (m.id == id) return m;
    }
    return null;
  }

  bool phoneExists(String phone, {String? exceptId}) =>
      _members.any((m) => m.phone == phone && m.id != exceptId);

  void addMember(Member m) {
    _members.add(m);
    _commit();
  }

  void saveChanges() => _commit();

  int deleteMember(Member m) {
    final index = _members.indexOf(m);
    _members.remove(m);
    _commit();
    return index;
  }

  void insertMember(int index, Member m) {
    final i = index > _members.length ? _members.length : index;
    _members.insert(i < 0 ? 0 : i, m);
    _commit();
  }

  void setPaid(Member m, bool value) {
    m.paid = value;
    _commit();
  }

  /// Renew: if still active the new period starts after the current expiry,
  /// otherwise it starts today. New fee is typed by the owner.
  void renew(Member m, String planName, int fee) {
    final base = m.isActive ? m.expiryDate : today();
    m.planName = planName;
    m.fee = fee;
    m.startDate = base;
    m.paid = false;
    _commit();
  }

  // ---------- Attendance ----------
  bool checkIn(Member m) {
    final key = dateKey(today());
    if (m.checkIns.contains(key)) return false;
    m.checkIns.add(key);
    _commit();
    return true;
  }

  void undoCheckIn(Member m) {
    m.checkIns.remove(dateKey(today()));
    _commit();
  }

  // ---------- Settings ----------
  void completeOnboarding() {
    _onboarded = true;
    _commit();
  }

  void setDark(bool v) {
    _dark = v;
    _commit();
  }

  void clearAll() {
    _members.clear();
    _commit();
  }

  void addDemoData() {
    final t = today();
    DateTime ago(int d) => DateTime(t.year, t.month, t.day - d);
    final demo = <Member>[
      Member(
          id: newId(), name: 'Ali Khan', phone: '03001234501',
          planName: 'Monthly', fee: 3000, startDate: ago(5), paid: true,
          checkIns: [dateKey(t), dateKey(ago(1)), dateKey(ago(3))]),
      Member(
          id: newId(), name: 'Sara Ahmed', phone: '03001234502',
          planName: 'Quarterly', fee: 8000, startDate: ago(20), paid: true,
          checkIns: [dateKey(ago(1)), dateKey(ago(2))]),
      Member(
          id: newId(), name: 'Hamza Malik', phone: '03001234503',
          planName: 'Monthly', fee: 2500, startDate: ago(25), paid: false,
          checkIns: [dateKey(t)]),
      Member(
          id: newId(), name: 'Ayesha Noor', phone: '03001234504',
          planName: 'Monthly', fee: 3000, startDate: ago(45), paid: true,
          checkIns: [dateKey(ago(40))]),
      Member(
          id: newId(), name: 'Bilal Hussain', phone: '03001234505',
          planName: 'Yearly', fee: 28000, startDate: ago(100), paid: true),
    ];
    for (final d in demo) {
      if (!phoneExists(d.phone)) _members.add(d);
    }
    _commit();
  }
}