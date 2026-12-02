import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/member.dart';
import '../services/gym_store.dart';
import '../utils/helpers.dart';

/// Add a new member or edit an existing one.
class MemberFormScreen extends StatefulWidget {
  final Member? member;
  const MemberFormScreen({super.key, this.member});

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _fee;
  late String _planName;
  late DateTime _startDate;
  late bool _paid;
  bool _dirty = false;

  bool get _editing => widget.member != null;

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    _name = TextEditingController(text: m?.name ?? '');
    _phone = TextEditingController(text: m?.phone ?? '');
    _fee = TextEditingController(text: m == null ? '' : '${m.fee}');
    _planName = m?.planName ?? plans.first.name;
    _startDate = m?.startDate ?? today();
    _paid = m?.paid ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _fee.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<bool> _confirmDiscard() async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your changes have not been saved.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep editing')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Discard')),
        ],
      ),
    );
    return r ?? false;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      showSnack(context, 'Please fix the highlighted fields');
      return;
    }
    final store = context.read<GymStore>();
    final messenger = ScaffoldMessenger.of(context);
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    final fee = int.parse(_fee.text.trim());
    final m = widget.member;

    if (m == null) {
      store.addMember(Member(
        id: store.newId(),
        name: name,
        phone: phone,
        planName: _planName,
        fee: fee,
        startDate: _startDate,
        paid: _paid,
      ));
    } else {
      m.name = name;
      m.phone = phone;
      m.planName = _planName;
      m.fee = fee;
      m.startDate = _startDate;
      m.paid = _paid;
      store.saveChanges();
    }

    _dirty = false;
    Navigator.of(context).pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
        SnackBar(content: Text(m == null ? '$name added' : 'Changes saved')));
  }

  @override
  Widget build(BuildContext context) {
    final plan = planByName(_planName);
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final leave = await _confirmDiscard();
        if (leave && mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_editing ? 'Edit Member' : 'New Member')),
        body: Form(
          key: _formKey,
          onChanged: _markDirty,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: fieldDecoration('Full name', Icons.person),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.length < 3) return 'Enter at least 3 characters';
                  if (RegExp(r'\d').hasMatch(t)) {
                    return 'Name cannot contain numbers';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                decoration: fieldDecoration('Phone number', Icons.phone,
                    hint: '03XXXXXXXXX'),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (!RegExp(r'^03\d{9}$').hasMatch(t)) {
                    return 'Enter 11 digits starting with 03';
                  }
                  final store = context.read<GymStore>();
                  if (store.phoneExists(t, exceptId: widget.member?.id)) {
                    return 'This number is already registered';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Text('Membership plan',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  for (final p in plans)
                    ButtonSegment<String>(value: p.name, label: Text(p.name)),
                ],
                selected: {_planName},
                onSelectionChanged: (s) {
                  setState(() => _planName = s.first);
                  _markDirty();
                },
              ),
              const SizedBox(height: 6),
              Text('Valid for ${plan.days} days',
                  style: theme.textTheme.bodySmall),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fee,
                keyboardType: TextInputType.number,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(7),
                ],
                decoration: fieldDecoration('Fee (PKR)', Icons.payments_outlined,
                    hint: 'e.g. 3000'),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null || n <= 0) return 'Enter the fee amount';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Start date'),
                  subtitle: Text(formatDate(_startDate)),
                  trailing: const Icon(Icons.edit_calendar),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _startDate,
                      firstDate: DateTime(2020),
                      lastDate: today().add(const Duration(days: 365)),
                    );
                    if (d != null) {
                      setState(() => _startDate = d);
                      _markDirty();
                    }
                  },
                ),
              ),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                child: SwitchListTile(
                  title: const Text('Fee paid'),
                  subtitle:
                      Text(_paid ? 'Payment received' : 'Payment pending'),
                  value: _paid,
                  onChanged: (v) {
                    setState(() => _paid = v);
                    _markDirty();
                  },
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(_editing ? 'Save changes' : 'Add member'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}