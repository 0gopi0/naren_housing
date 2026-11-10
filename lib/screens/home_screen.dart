import 'package:flutter/material.dart';

import '../models/property.dart';
import '../state/property_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/property_card.dart';
import 'property_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onBrowse, required this.onOpenSaved});

  final void Function(String query) onBrowse;
  final VoidCallback onOpenSaved;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  final _store = PropertyStore.instance;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Property p) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PropertyDetailScreen(property: p)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final featured = _store.properties.take(3).toList();
        return RefreshIndicator(
          color: AppColors.navy,
          onRefresh: _store.refresh,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _hero(context),
              _searchBox(context),
              _stats(),
              _quickActions(),
              if (_store.loading && _store.properties.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator(color: AppColors.navy)),
                )
              else if (_store.error != null && _store.properties.isEmpty)
                ErrorView(message: _store.error!, onRetry: _store.refresh)
              else ...[
                SectionTitle(
                  title: 'Latest listings',
                  subtitle: _store.offline
                      ? 'Showing saved listings — you appear to be offline.'
                      : 'Freshly listed properties from Naren Housing.',
                  action: TextButton(
                    onPressed: () => widget.onBrowse(''),
                    child: const Text('View all', style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600)),
                  ),
                ),
                for (final p in featured)
                  PropertyCard(
                    property: p,
                    saved: _store.isSaved(p.id),
                    onToggleSave: () => _store.toggleSaved(p.id),
                    onTap: () => _open(p),
                  ),
                _whyUs(),
                _footerCta(context),
                const SizedBox(height: 24),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _hero(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy, AppColors.navyDeep],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
                ),
                child: ClipOval(
                  child: Image.asset('assets/logo.png', width: 46, height: 46, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NAREN HOUSING',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Real Estate & Construction · Trichy',
                    style: TextStyle(color: Color(0xFFB9C4CD), fontSize: 11.5, letterSpacing: 0.3),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 26),
          const Text(
            'Find a property\nyou can call home.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          const SizedBox(width: 54, child: GoldRule()),
          const SizedBox(height: 12),
          const Text(
            'Buying, selling, renting and construction — handled with\ntransparency and professionalism.',
            style: TextStyle(color: Color(0xFFC3CDD6), fontSize: 12.5, height: 1.55),
          ),
        ],
      ),
    );
  }

  Widget _searchBox(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
            boxShadow: const [
              BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 8)),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.muted),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onSubmitted: widget.onBrowse,
                  decoration: const InputDecoration(
                    hintText: 'Search area, project or type',
                    hintStyle: TextStyle(fontSize: 13.5, color: AppColors.muted),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => widget.onBrowse(_search.text),
                child: const Text('Search', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stats() {
    final total = _store.properties.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Row(
        children: [
          _stat('$total', 'Listings'),
          const SizedBox(width: 10),
          _stat('${_store.locations.length}', 'Locations'),
          const SizedBox(width: 10),
          _stat('6+', 'Years'),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }

  Widget _quickActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          _action(Icons.call_rounded, 'Call', openCall),
          const SizedBox(width: 10),
          _action(Icons.chat_rounded, 'WhatsApp', () => openWhatsApp(
                message: 'Hello Naren Housing, I would like to know more about your properties.',
              )),
          const SizedBox(width: 10),
          _action(Icons.favorite_border_rounded, 'Saved', widget.onOpenSaved),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.gold, size: 19),
              const SizedBox(height: 5),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _whyUs() {
    const points = [
      ('Verified listings', 'Every project is inspected by our team before it is published.'),
      ('End-to-end support', 'Site visits, paperwork and registration handled in one place.'),
      ('Construction too', 'Build on your plot with the same team that sells it.'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Why Naren', subtitle: 'Six years of helping families in Trichy.'),
        for (final p in points)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.check_rounded, size: 14, color: Color(0xFF8A6A0B)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.$1, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text(p.$2, style: const TextStyle(fontSize: 12.5, color: AppColors.muted, height: 1.45)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _footerCta(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.navy, AppColors.navyDeep]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Looking to sell or rent?',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'List your property with us and reach serious buyers in Trichy.',
            style: TextStyle(color: Color(0xFFC3CDD6), fontSize: 12.5, height: 1.5),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.navyDeep),
            onPressed: () => openWhatsApp(
              message: 'Hello Naren Housing, I want to list my property for sale.',
            ),
            child: const Text('Talk to us'),
          ),
        ],
      ),
    );
  }
}
