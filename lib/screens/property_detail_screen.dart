import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/property.dart';
import '../state/property_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class PropertyDetailScreen extends StatefulWidget {
  const PropertyDetailScreen({super.key, required this.property});

  final Property property;

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  final _store = PropertyStore.instance;
  late List<String> _images;
  bool _loadingImages = true;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _images = widget.property.images;
    _loadingImages = _images.isEmpty;
    _loadImages();
  }

  Future<void> _loadImages() async {
    if (_images.isNotEmpty) return;
    final urls = await _store.imagesFor(widget.property);
    if (!mounted) return;
    setState(() {
      _images = urls;
      _loadingImages = false;
    });
  }

  String get _enquiry {
    return 'Hello Naren Housing,\n\nI am interested in "${widget.property.title}"'
        '${widget.property.location.isEmpty ? '' : ' at ${widget.property.location}'}.\n'
        'Please share the price and availability.\n\n${widget.property.link}';
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.property;
    final saved = _store.isSaved(p.id);
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.surface,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 230,
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
                actions: [
                  IconButton(
                    tooltip: saved ? 'Remove from saved' : 'Save',
                    onPressed: () => _store.toggleSaved(p.id),
                    icon: Icon(
                      saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: saved ? AppColors.gold : Colors.white,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Share',
                    onPressed: _share,
                    icon: const Icon(Icons.ios_share_rounded),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _gallery(),
                ),
              ),
              SliverToBoxAdapter(child: _body(p)),
            ],
          ),
          bottomNavigationBar: ActionBar(enquiryMessage: _enquiry, onShare: _share),
        );
      },
    );
  }

  Future<void> _share() async {
    final p = widget.property;
    await SharePlus.instance.share(
      ShareParams(
        subject: 'Naren Housing — ${p.title}',
        text: '${p.title}\n${p.summary}\n\n${p.link}',
      ),
    );
  }

  Widget _gallery() {
    if (_loadingImages) {
      return const PropertyPlaceholder(height: 230);
    }
    if (_images.isEmpty) {
      return const PropertyPlaceholder(height: 230);
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: _images.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (context, i) => RemoteImage(url: _images[i], height: 230, fit: BoxFit.cover),
        ),
        if (_images.length > 1)
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _images.length; i++)
                  Container(
                    width: i == _page ? 16 : 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _page ? AppColors.gold : Colors.white70,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _body(Property p) {
    final specs = p.specs;
    final description = p.description;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (p.status.isNotEmpty) Pill(label: p.status, gold: true),
              const SizedBox(width: 8),
              if (p.type.isNotEmpty) Pill(label: p.type),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            p.title,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, height: 1.25),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 15, color: AppColors.muted),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  p.location.isEmpty ? 'Trichy, Tamil Nadu' : '${p.location}, Tamil Nadu',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ),
            ],
          ),
          if (p.labels.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final l in p.labels) Pill(label: l, icon: Icons.sell_outlined)],
            ),
          ],
          if (specs.isNotEmpty) ...[
            const SizedBox(height: 20),
            const GoldRule(),
            const SizedBox(height: 12),
            const Text('Property details', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < specs.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        border: i == specs.length - 1
                            ? null
                            : const Border(bottom: BorderSide(color: AppColors.line)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 4,
                            child: Text(
                              specs.keys.elementAt(i),
                              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
                            ),
                          ),
                          Expanded(
                            flex: 6,
                            child: Text(
                              specs.values.elementAt(i),
                              textAlign: TextAlign.right,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          const GoldRule(),
          const SizedBox(height: 12),
          const Text('About this property', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            description.isEmpty ? 'Contact our team for full details about this listing.' : description,
            style: const TextStyle(fontSize: 13.5, height: 1.65, color: AppColors.ink),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_outlined, color: AppColors.gold, size: 20),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Site visits available. Talk to our team before you decide.',
                    style: TextStyle(color: Colors.white, fontSize: 12.5, height: 1.45),
                  ),
                ),
                TextButton(
                  onPressed: openCall,
                  child: const Text('Call', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
