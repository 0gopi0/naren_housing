import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';

/// Public contact points of the agency.
class Contact {
  static const phone = '7550066922';
  static const phoneIntl = '+917550066922';
  static const email = 'narenestagency@gmail.com';
  static const whatsapp = '917550066922';
  static const website = 'https://narenhousing.com';
  static const address = 'Naren Real Estate Agency, Trichy, Tamil Nadu';
  static const hours = 'Mon – Sat, 9:30 AM – 7:00 PM';
}

Future<void> openCall() => _launch('tel:${Contact.phoneIntl}');

Future<void> openWhatsApp({String message = ''}) {
  final suffix = message.isEmpty ? '' : '?text=${Uri.encodeComponent(message)}';
  return _launch('https://wa.me/${Contact.whatsapp}$suffix');
}

Future<void> openEmail({String subject = 'Property enquiry'}) => _launch(
      'mailto:${Contact.email}?subject=${Uri.encodeComponent(subject)}',
    );

Future<void> openMap() => _launch(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(Contact.address)}',
    );

Future<void> _launch(String url) async {
  final uri = Uri.parse(url);
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Silently ignore unsupported schemes (e.g. tel: inside a desktop browser).
  }
}

class RemoteImage extends StatelessWidget {
  const RemoteImage({
    super.key,
    required this.url,
    this.height = 160,
    this.width = double.infinity,
    this.radius = 0,
    this.fit = BoxFit.cover,
  });

  final String url;
  final double height;
  final double width;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url,
        height: height,
        width: width,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            height: height,
            width: width,
            color: AppColors.line,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold),
            ),
          );
        },
        errorBuilder: (context, error, stack) => Container(
          height: height,
          width: width,
          color: AppColors.navy,
          alignment: Alignment.center,
          child: const Icon(Icons.apartment_rounded, color: AppColors.gold, size: 34),
        ),
      ),
    );
  }
}

/// Navy gradient placeholder used when a listing has no photograph.
class PropertyPlaceholder extends StatelessWidget {
  const PropertyPlaceholder({super.key, this.height = 150, this.radius = 0});
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.navy, AppColors.navyDeep],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/logo.png', height: height * 0.42, fit: BoxFit.contain),
              const SizedBox(height: 6),
              const GoldRule(width: 34, height: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
              ),
              ?action,
            ],
          ),
          const SizedBox(height: 6),
          const GoldRule(),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle!, style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.45)),
          ],
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, this.icon, this.gold = false});

  final String label;
  final IconData? icon;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final bg = gold ? AppColors.gold.withValues(alpha: 0.16) : Colors.white;
    final fg = gold ? const Color(0xFF8A6A0B) : AppColors.navy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: gold ? AppColors.gold.withValues(alpha: 0.5) : AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: fg),
          ),
        ],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 42, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.5),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppColors.gold),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.5),
            ),
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    );
  }
}

/// Sticky action bar used on listing detail pages.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.enquiryMessage, this.onShare});

  final String enquiryMessage;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: openCall,
                icon: const Icon(Icons.call_rounded, size: 18),
                label: const Text('Call'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E7A46)),
                onPressed: () => openWhatsApp(message: enquiryMessage),
                icon: const Icon(Icons.chat_rounded, size: 18),
                label: const Text('WhatsApp enquiry'),
              ),
            ),
            if (onShare != null) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: onShare,
                icon: const Icon(Icons.ios_share_rounded, color: AppColors.navy),
                tooltip: 'Share',
              ),
            ],
          ],
        ),
      ),
    );
  }
}
