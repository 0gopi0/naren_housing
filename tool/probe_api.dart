// Debug probe: prints what the app pulls from the live WordPress API.
// Run with: flutter pub run tool/probe_api.dart   (or: dart run tool/probe_api.dart)
// ignore_for_file: avoid_print
import 'package:naren_housing/api/wp_api.dart';

Future<void> main() async {
  final api = WpApi();
  final properties = await api.fetchProperties();
  print('properties: ${properties.length}');
  for (final p in properties.take(3)) {
    final images = await api.fetchImages(p.link, postId: p.id);
    print('- ${p.title} [${p.type} / ${p.location} / ${p.status}] specs=${p.specs.length} images=${images.length}');
    for (final url in images.take(2)) {
      print('    $url');
    }
  }
  final about = await api.fetchPageText('about');
  print('about text: ${about.length} chars');
}
