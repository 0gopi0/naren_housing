import 'package:flutter/material.dart';

import '../state/property_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/property_card.dart';
import 'property_detail_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = PropertyStore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Saved properties')),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final saved = store.savedProperties;
          if (saved.isEmpty) {
            return const EmptyView(
              icon: Icons.favorite_border_rounded,
              title: 'Nothing saved yet',
              subtitle: 'Tap the heart on any listing to keep it here for later.',
            );
          }
          return ListView(
            padding: const EdgeInsets.only(top: 10, bottom: 20),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  '${saved.length} ${saved.length == 1 ? 'property' : 'properties'} saved on this device',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
                ),
              ),
              for (final p in saved)
                PropertyCard(
                  property: p,
                  saved: true,
                  onToggleSave: () => store.toggleSaved(p.id),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PropertyDetailScreen(property: p)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
