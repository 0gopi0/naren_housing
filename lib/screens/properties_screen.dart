import 'package:flutter/material.dart';

import '../models/property.dart';
import '../state/property_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/property_card.dart';
import 'property_detail_screen.dart';

class PropertiesScreen extends StatefulWidget {
  const PropertiesScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  final _store = PropertyStore.instance;
  final _search = TextEditingController();
  String _typeFilter = 'All';
  String _statusFilter = 'All';

  @override
  void initState() {
    super.initState();
    _search.text = widget.initialQuery;
  }

  @override
  void didUpdateWidget(covariant PropertiesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery && widget.initialQuery.isNotEmpty) {
      _search.text = widget.initialQuery;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Property> _filtered() {
    final q = _search.text.trim().toLowerCase();
    return _store.properties.where((p) {
      if (_typeFilter != 'All' && p.type != _typeFilter) return false;
      if (_statusFilter != 'All' && p.status != _statusFilter) return false;
      if (q.isEmpty) return true;
      return '${p.title} ${p.location} ${p.type} ${p.description}'.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final items = _filtered();
        final statuses = <String>{'All', ..._store.properties.map((p) => p.status).where((s) => s.isNotEmpty)};
        return Column(
          children: [
            Container(
              color: AppColors.navy,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded, color: AppColors.muted, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _search,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Search location, project or type',
                              hintStyle: TextStyle(fontSize: 13, color: AppColors.muted),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        if (_search.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _search.clear();
                              setState(() {});
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final s in statuses.toList()..sort())
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(s),
                              selected: _statusFilter == s,
                              onSelected: (_) => setState(() => _statusFilter = s),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_store.types.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final t in ['All', ..._store.types])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(t),
                                selected: _typeFilter == t,
                                onSelected: (_) => setState(() => _typeFilter = t),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.navy,
                onRefresh: _store.refresh,
                child: _store.loading && _store.properties.isEmpty
                    ? const Center(child: CircularProgressIndicator(color: AppColors.navy))
                    : items.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 60),
                              EmptyView(
                                icon: Icons.search_off_rounded,
                                title: 'No matching properties',
                                subtitle: 'Try a different area, type or clear the filters.',
                                action: OutlinedButton(
                                  onPressed: () {
                                    _search.clear();
                                    setState(() {
                                      _typeFilter = 'All';
                                      _statusFilter = 'All';
                                    });
                                  },
                                  child: const Text('Clear filters'),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(top: 8, bottom: 20),
                            itemCount: items.length + 1,
                            itemBuilder: (context, i) {
                              if (i == 0) {
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 5, 16, 8),
                                  child: Text(
                                    '${items.length} ${items.length == 1 ? 'property' : 'properties'} found',
                                    style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
                                  ),
                                );
                              }
                              final p = items[i - 1];
                              return PropertyCard(
                                property: p,
                                saved: _store.isSaved(p.id),
                                onToggleSave: () => _store.toggleSaved(p.id),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => PropertyDetailScreen(property: p)),
                                ),
                              );
                            },
                          ),
              ),
            ),
          ],
        );
      },
    );
  }
}
