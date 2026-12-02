import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/member.dart';
import '../services/gym_store.dart';
import '../utils/helpers.dart';
import '../widgets/status_chip.dart';
import 'member_detail_screen.dart';

/// Screen 5: one-tap daily check-in.
class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  Widget _action(BuildContext context, GymStore store, Member m) {
    if (m.checkedInToday) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: Colors.green),
          const SizedBox(width: 4),
          const Text('Present'),
          IconButton(
            tooltip: 'Undo check-in',
            icon: const Icon(Icons.undo),
            onPressed: () {
              store.undoCheckIn(m);
              showSnack(context, '${m.name} check-in removed');
            },
          ),
        ],
      );
    }
    if (!m.isActive) return StatusChip(m);
    return FilledButton.tonal(
      onPressed: () {
        store.checkIn(m);
        showUndoSnack(
            context, '${m.name} checked in', () => store.undoCheckIn(m));
      },
      child: const Text('Check in'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<GymStore>();
    final theme = Theme.of(context);
    final members = [...s.members]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    if (members.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No members yet.\nAdd members first to record attendance.',
              textAlign: TextAlign.center),
        ),
      );
    }

    final active = s.activeCount;
    final present = s.todayCheckIns;
    final progress =
        active == 0 ? 0.0 : (present > active ? 1.0 : present / active);

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Today: ${formatDate(DateTime.now())}',
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('$present checked in \u2022 $active active members'),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(8),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            children: [
              for (final m in members)
                Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => MemberDetailScreen(memberId: m.id)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          CircleAvatar(
                              child: Text(m.name.isEmpty
                                  ? '?'
                                  : m.name[0].toUpperCase())),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.name,
                                    style: theme.textTheme.titleMedium),
                                Text(
                                  m.isActive
                                      ? '${m.daysLeft} days left'
                                      : 'Expired - renew first',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          _action(context, s, m),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}