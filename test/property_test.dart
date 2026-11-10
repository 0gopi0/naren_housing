import 'package:flutter_test/flutter_test.dart';
import 'package:naren_housing/models/property.dart';

void main() {
  group('Property.fromWp', () {
    final json = <String, dynamic>{
      'id': 1234,
      'slug': 'trichy-green-heights',
      'link': 'https://narenhousing.com/property/trichy-green-heights/',
      'title': {'rendered': 'Trichy Green Heights'},
      'content': {
        'rendered': '<p>Premium east-facing plots in a gated layout.</p>'
            '<ul><li>Plot Area (UDS): 2400 sqft</li><li>Facing: East</li></ul>',
      },
      '_embedded': {
        'wp:term': [
          [
            {'id': 29, 'taxonomy': 'property_type', 'name': 'Apartments'},
            {'id': 120, 'taxonomy': 'property_location', 'name': 'K.K. Nagar'},
            {'id': 54, 'taxonomy': 'property_status', 'name': 'For Sale'},
            {'id': 7, 'taxonomy': 'property_label', 'name': 'Ready to move'},
          ],
        ],
      },
    };

    test('reads taxonomy names from the embedded terms', () {
      final p = Property.fromWp(json);
      expect(p.id, 1234);
      expect(p.title, 'Trichy Green Heights');
      expect(p.type, 'Apartments');
      expect(p.location, 'K.K. Nagar');
      expect(p.status, 'For Sale');
      expect(p.labels, contains('Ready to move'));
    });

    test('flattens the body html into description and specs', () {
      final p = Property.fromWp(json);
      expect(p.description, contains('Premium east-facing plots'));
      expect(p.description, isNot(contains('<li>')));
      expect(p.specs['Plot Area (UDS)'], '2400 sqft');
      expect(p.specs['Facing'], 'East');
    });

    test('round-trips through the offline cache format', () {
      final p = Property.fromWp(json).withImages(['https://example.com/a.jpg']);
      final restored = Property.fromJson(p.toJson());
      expect(restored.title, p.title);
      expect(restored.images, p.images);
      expect(restored.specs, p.specs);
    });
  });
}
