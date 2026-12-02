import '../utils/helpers.dart';

class Member {
  final String id;
  String name;
  String phone;
  String planName;
  int fee;
  DateTime startDate;
  bool paid;
  final List<String> checkIns; // dates as yyyy-MM-dd

  Member({
    required this.id,
    required this.name,
    required this.phone,
    required this.planName,
    required this.fee,
    required this.startDate,
    this.paid = false,
    List<String>? checkIns,
  }) : checkIns = checkIns ?? <String>[];

  Plan get plan => planByName(planName);
  DateTime get expiryDate =>
      DateTime(startDate.year, startDate.month, startDate.day + plan.days);
  int get daysLeft => daysBetween(today(), expiryDate);
  bool get isActive => daysLeft >= 0;
  bool get expiringSoon => isActive && daysLeft <= 7;
  bool get checkedInToday => checkIns.contains(dateKey(today()));
  int get totalVisits => checkIns.length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'planName': planName,
        'fee': fee,
        'startDate': startDate.toIso8601String(),
        'paid': paid,
        'checkIns': checkIns,
      };

  factory Member.fromJson(Map<String, dynamic> j) => Member(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
        planName: j['planName'] as String,
        fee: (j['fee'] as int?) ?? 0,
        startDate: DateTime.parse(j['startDate'] as String),
        paid: (j['paid'] as bool?) ?? false,
        checkIns: List<String>.from((j['checkIns'] as List?) ?? const []),
      );
}