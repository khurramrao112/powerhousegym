import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/member.dart';
import '../services/gym_store.dart';
import '../widgets/member_tile.dart';

enum MemberFilter { all, active, expiring, expired, unpaid }

/// Screen 2: searchable and filterable list of members.
class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final _search = TextEditingController();
  String _query = '';
  MemberFilter _filter = MemberFilter.all;

  static const _labels = {
    MemberFilter.all: 'All',
    MemberFilter.active: 'Active',
    MemberFilter.expiring: 'Expiring',
    MemberFilter.expired: 'Expired',
    MemberFilter.unpaid: 'Unpaid',
  };

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Member m, MemberFilter f) => switch (f) {
        MemberFilter.all => true,
        MemberFilter.active => m.isActive,
        MemberFilter.expiring => m.expiringSoon,
        MemberFilter.expired => !m.isActive,
        MemberFilter.unpaid => !m.paid,
      };

  @override
  Widget build(BuildContext context) {
    final all = context.watch<GymStore>().members;
    final q = _query.trim().toLowerCase();
    final list = all
        .where((m) => _matches(m, _filter))
        .where((m) => q.isEmpty ||
            m.name.toLowerCase().contains(q) ||
            m.phone.contains(q))
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search by name or phone',
              prefixIcon: const Icon(Icons.search),
              
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (final f in MemberFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                        '${_labels[f]} (${all.where((m) => _matches(m, f)).length})'),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      all.isEmpty
                          ? 'No members yet.\nTap "Add Member" to create the first one.'
                          : 'No members match your search or filter.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                  children: [for (final m in list) MemberTile(m)],
                ),
        ),
      ],
    );
  }
}