import 'package:flutter/material.dart';
import '../models/member.dart';
import '../screens/member_detail_screen.dart';
import '../utils/helpers.dart';
import 'status_chip.dart';

/// One member row. Tapping it opens the detail screen.
class MemberTile extends StatelessWidget {
  final Member member;
  const MemberTile(this.member, {super.key});

  @override
  Widget build(BuildContext context) {
    final m = member;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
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
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: Text(m.name.isEmpty ? '?' : m.name[0].toUpperCase()),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.name,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                        '${m.planName} \u2022 ${formatMoney(m.fee)} \u2022 till ${formatDate(m.expiryDate)}',
                        style: theme.textTheme.bodySmall),
                    if (!m.paid)
                      Text('Fee unpaid',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(m),
            ],
          ),
        ),
      ),
    );
  }
}