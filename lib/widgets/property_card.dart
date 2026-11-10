import 'package:flutter/material.dart';

import '../models/property.dart';
import '../theme.dart';
import 'common.dart';

class PropertyCard extends StatelessWidget {
  const PropertyCard({
    super.key,
    required this.property,
    required this.onTap,
    required this.saved,
    required this.onToggleSave,
    this.compact = false,
  });

  final Property property;
  final VoidCallback onTap;
  final bool saved;
  final VoidCallback onToggleSave;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final hasImage = property.images.isNotEmpty;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        label: '${property.title}. ${property.location}. ${property.type}. ${property.status}.',
        child: InkWell(
          onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                if (hasImage)
                  RemoteImage(url: property.images.first, height: compact ? 130 : 165, fit: BoxFit.cover)
                else
                  PropertyPlaceholder(height: compact ? 130 : 165),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.navy.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      property.status.isEmpty ? 'Listing' : property.status,
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: onToggleSave,
                      iconSize: 20,
                      tooltip: saved ? 'Remove from saved' : 'Save property',
                      icon: Icon(
                        saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: saved ? const Color(0xFFB3261E) : AppColors.navy,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, height: 1.25),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 14, color: AppColors.muted),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          property.location.isEmpty ? 'Trichy, Tamil Nadu' : property.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
                        ),
                      ),
                      if (property.type.isNotEmpty) Pill(label: property.type, gold: true),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 8),
                    Text(
                      property.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: AppColors.muted, height: 1.45),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
