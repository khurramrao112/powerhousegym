import 'package:flutter/material.dart';

const Color brandColor = Color(0xFF0F766E);
const Color brandDark = Color(0xFF0B2530);
const LinearGradient brandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0B2530), Color(0xFF0F766E)],
);

/// Membership plan (name and validity in days). Fee is typed per member.
class Plan {
  final String name;
  final int days;
  const Plan(this.name, this.days);
}

const List<Plan> plans = [
  Plan('Monthly', 30),
  Plan('Quarterly', 90),
  Plan('Yearly', 365),
];

Plan planByName(String name) =>
    plans.firstWhere((p) => p.name == name, orElse: () => plans.first);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime today() => dateOnly(DateTime.now());

int daysBetween(DateTime from, DateTime to) {
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays;
}

String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String formatMoney(int amount) {
  final s = amount
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  return 'PKR $s';
}

InputDecoration fieldDecoration(String label, IconData icon, {String? hint}) =>
    InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
    );

void showSnack(BuildContext context, String message) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(content: Text(message)));
}

void showUndoSnack(BuildContext context, String message, VoidCallback onUndo) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(message),
    action: SnackBarAction(label: 'UNDO', onPressed: onUndo),
  ));
}