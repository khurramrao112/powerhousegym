import 'package:flutter/material.dart';
import '../models/member.dart';

String statusText(Member m) {
  if (!m.isActive) return 'Expired';
  if (m.expiringSoon) {
    return m.daysLeft == 0 ? 'Expires today' : 'Expiring in ${m.daysLeft}d';
  }
  return 'Active';
}

Color statusColor(BuildContext context, Member m) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  if (!m.isActive) return dark ? Colors.redAccent : Colors.red.shade800;
  if (m.expiringSoon) return dark ? Colors.orangeAccent : Colors.orange.shade900;
  return dark ? Colors.greenAccent : Colors.green.shade800;
}

/// Colour + text (never colour alone) so status is readable by everyone.
class StatusChip extends StatelessWidget {
  final Member member;
  const StatusChip(this.member, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = statusColor(context, member);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withAlpha(40),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        statusText(member),
        style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}