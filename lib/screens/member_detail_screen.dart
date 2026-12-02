import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/member.dart';
import '../services/gym_store.dart';
import '../utils/helpers.dart';
import '../widgets/status_chip.dart';
import 'member_form_screen.dart';

/// Full profile of one member with all actions in one place.
class MemberDetailScreen extends StatelessWidget {
  final String memberId;
  const MemberDetailScreen({super.key, required this.memberId});

  Future<void> _delete(BuildContext context, Member m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete member?'),
        content: Text('${m.name} and the visit history will be removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final store = context.read<GymStore>();
    final messenger = ScaffoldMessenger.of(context);
    final index = store.deleteMember(m);
    Navigator.of(context).pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text('${m.name} deleted'),
      action: SnackBarAction(
        label: 'UNDO',
        onPressed: () => store.insertMember(index, m),
      ),
    ));
  }

  Future<void> _renew(BuildContext context, Member m) async {
    String plan = m.planName;
    final feeCtrl = TextEditingController(text: '${m.fee}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Renew membership'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (final p in plans)
                    ChoiceChip(
                      label: Text(p.name),
                      selected: plan == p.name,
                      onSelected: (_) => setS(() => plan = p.name),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: feeCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(7),
                ],
                decoration:
                    fieldDecoration('Fee (PKR)', Icons.payments_outlined),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Renew')),
          ],
        ),
      ),
    );
    final fee = int.tryParse(feeCtrl.text.trim()) ?? 0;
    if (ok != true || !context.mounted) return;
    if (fee <= 0) {
      showSnack(context, 'Please enter a valid fee');
      return;
    }
    context.read<GymStore>().renew(m, plan, fee);
    showSnack(context, 'Renewed. Valid till ${formatDate(m.expiryDate)}');
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GymStore>();
    final m = store.byId(memberId);
    if (m == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Member not found')),
      );
    }
    final theme = Theme.of(context);
    final visits = [...m.checkIns]..sort();
    final recent = visits.reversed.take(7).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Details'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MemberFormScreen(member: m)),
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, m),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              gradient: brandGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Colors.white,
                  foregroundColor: brandDark,
                  child: Text(m.name.isEmpty ? '?' : m.name[0].toUpperCase(),
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 10),
                Text(m.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                Text(m.phone,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: Colors.white70)),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: StatusChip(m),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                _InfoRow(Icons.card_membership, 'Plan', m.planName),
                _InfoRow(Icons.play_arrow, 'Started', formatDate(m.startDate)),
                _InfoRow(Icons.event, 'Valid till', formatDate(m.expiryDate)),
                _InfoRow(Icons.payments_outlined, 'Fee', formatMoney(m.fee)),
                _InfoRow(Icons.receipt_long, 'Payment',
                    m.paid ? 'Paid' : 'Unpaid'),
                _InfoRow(Icons.directions_run, 'Total visits',
                    '${m.totalVisits}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: Icon(m.checkedInToday ? Icons.check : Icons.how_to_reg),
            label: Text(
                m.checkedInToday ? 'Checked in today' : 'Check in today'),
            onPressed: (m.checkedInToday || !m.isActive)
                ? null
                : () {
                    store.checkIn(m);
                    showUndoSnack(context, '${m.name} checked in',
                        () => store.undoCheckIn(m));
                  },
          ),
          if (!m.isActive)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Membership expired. Renew to allow check-in.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: Icon(m.paid ? Icons.money_off : Icons.attach_money),
                  label: Text(m.paid ? 'Mark unpaid' : 'Mark paid'),
                  onPressed: () {
                    store.setPaid(m, !m.paid);
                    showSnack(context,
                        m.paid ? 'Marked as paid' : 'Marked as unpaid');
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.autorenew),
                  label: const Text('Renew'),
                  onPressed: () => _renew(context, m),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Recent visits',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          if (recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No visits recorded yet.'),
            )
          else
            for (final k in recent)
              ListTile(
                dense: true,
                leading: const Icon(Icons.check_circle_outline),
                title: Text(formatDate(DateTime.parse(k))),
              ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label),
      trailing: Text(value,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}