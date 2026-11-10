import 'package:flutter/material.dart';

import '../api/wp_api.dart';
import '../state/property_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _api = WpApi();
  String _text = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final text = await _api.fetchPageText('about');
    if (!mounted) return;
    setState(() {
      _text = text;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = PropertyStore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('About Naren')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.navy, AppColors.navyDeep],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipOval(
                  child: Image.asset('assets/logo.png', width: 56, height: 56, fit: BoxFit.cover),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Naren Real Estate Agency',
                  style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const SizedBox(width: 44, child: GoldRule()),
                const SizedBox(height: 10),
                const Text(
                  'Six years of trust in real estate and construction across Trichy — '
                  'buying, selling, renting and building, handled transparently.',
                  style: TextStyle(color: Color(0xFFC3CDD6), fontSize: 12.5, height: 1.6),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: Row(
              children: [
                _stat('6+', 'Years'),
                const SizedBox(width: 10),
                _stat('${store.properties.length}', 'Listings'),
                const SizedBox(width: 10),
                _stat('${store.locations.length}', 'Areas'),
              ],
            ),
          ),
          const SectionTitle(title: 'Our story'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator(color: AppColors.navy)),
                  )
                : Text(
                    _text.isEmpty
                        ? 'Naren Real Estate Agency helps families, investors and businesses find the right '
                            'property in Trichy. From the first site visit to registration, and from plot to '
                            'finished construction, one team handles it end to end.'
                        : _text,
                    style: const TextStyle(fontSize: 13.5, height: 1.7, color: AppColors.ink),
                  ),
          ),
          const SectionTitle(title: 'What we do'),
          for (final s in const [
            ('Buy a property', 'Verified plots, villas and apartments across Trichy.'),
            ('Sell a property', 'Valuation, listing and buyer matching handled for you.'),
            ('Rent a property', 'Residential and commercial rentals with clear agreements.'),
            ('Construction', 'Design-to-handover build services on your own land.'),
          ])
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.home_work_outlined, size: 18, color: Color(0xFF8A6A0B)),
              ),
              title: Text(s.$1, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text(
                s.$2,
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted, height: 1.4),
              ),
            ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: openCall,
              icon: const Icon(Icons.call_rounded, size: 18),
              label: const Text('Call ${Contact.phone}'),
            ),
          ),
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
}
