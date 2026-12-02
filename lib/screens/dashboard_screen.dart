import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/gym_store.dart';
import '../utils/helpers.dart';
import '../widgets/member_tile.dart';
import '../widgets/stat_card.dart';
import 'member_form_screen.dart';

/// Home: overview + things that need attention.
class DashboardScreen extends StatelessWidget {
  final void Function(int tabIndex) onGoTo;
  const DashboardScreen({super.key, required this.onGoTo});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<GymStore>();
    final theme = Theme.of(context);

    final attention = s.members
        .where((m) => !m.isActive || m.expiringSoon || !m.paid)
        .toList()
      ..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: brandGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_greeting(),
                            style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        const SizedBox(height: 2),
                        Text(formatDate(DateTime.now()),
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: Colors.white70)),
                      ],
                    ),
                  ),
                  const Icon(Icons.fitness_center,
                      size: 32, color: Colors.white70),
                ],
              ),
              const SizedBox(height: 18),
              Text('Fees collected',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.white70)),
              const SizedBox(height: 2),
              Text(formatMoney(s.revenue),
                  style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: StatCard(
              label: 'Active members',
              value: '${s.activeCount}',
              icon: Icons.groups,
              onTap: () => onGoTo(1),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatCard(
              label: 'Checked in today',
              value: '${s.todayCheckIns}',
              icon: Icons.how_to_reg,
              color: Colors.blue,
              onTap: () => onGoTo(2),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: StatCard(
              label: 'Expiring in 7 days',
              value: '${s.expiringSoonCount}',
              icon: Icons.timer_outlined,
              color: Colors.orange,
              onTap: () => onGoTo(1),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatCard(
              label: 'Unpaid fees',
              value: '${s.unpaidCount}',
              icon: Icons.warning_amber_rounded,
              color: theme.colorScheme.error,
              onTap: () => onGoTo(1),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.person_add),
            label: const Text('Add Member'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MemberFormScreen()),
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (s.members.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.fitness_center,
                      size: 40, color: theme.colorScheme.primary),
                  const SizedBox(height: 8),
                  Text('No members yet', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  const Text(
                    'Add your first member, or load sample data to explore the app.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Load demo data'),
                    onPressed: () {
                      context.read<GymStore>().addDemoData();
                      showSnack(context, 'Demo members added');
                    },
                  ),
                ],
              ),
            ),
          )
        else ...[
          Text('Needs attention',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (attention.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.check_circle_outline),
                title: Text('All good'),
                subtitle: Text('No expired memberships or unpaid fees.'),
              ),
            )
          else
            for (final m in attention.take(5)) MemberTile(m),
          if (attention.length > 5)
            TextButton(
              onPressed: () => onGoTo(1),
              child: Text('View all (${attention.length})'),
            ),
        ],
      ],
    );
  }
}