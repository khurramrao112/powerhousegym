import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/gym_store.dart';
import '../utils/helpers.dart';

/// Settings: appearance, data and about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<GymStore>();
    final theme = Theme.of(context);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const _SectionTitle('Appearance'),
              Card(
                margin: EdgeInsets.zero,
                child: SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Dark mode'),
                  subtitle: const Text('Easier on the eyes in dim light'),
                  value: s.dark,
                  onChanged: s.setDark,
                ),
              ),
              const SizedBox(height: 8),
              const _SectionTitle('Data'),
              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.auto_awesome),
                      title: const Text('Load demo data'),
                      subtitle: const Text('Adds 5 sample members'),
                      onTap: () {
                        context.read<GymStore>().addDemoData();
                        showSnack(context, 'Demo members added');
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.delete_forever,
                          color: theme.colorScheme.error),
                      title: Text('Delete all data',
                          style: TextStyle(color: theme.colorScheme.error)),
                      subtitle: const Text(
                          'Removes every member and attendance record'),
                      onTap: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete all data?'),
                            content: const Text('This cannot be undone.'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel')),
                              FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Delete everything')),
                            ],
                          ),
                        );
                        if (ok == true && context.mounted) {
                          context.read<GymStore>().clearAll();
                          showSnack(context, 'All data deleted');
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 28, top: 8),
          child: Column(
            children: [
              Icon(Icons.fitness_center,
                  size: 28, color: theme.colorScheme.primary),
              const SizedBox(height: 6),
              Text('PowerHouse Gym',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text('Version 1.0', style: theme.textTheme.bodySmall),
              const SizedBox(height: 2),
              Text('Developed by Muhammad Khurram',
                  style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Text(text,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold)),
    );
  }
}