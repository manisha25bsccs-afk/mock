import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/data/mock_groomers_data.dart';

void main() {
  test('All groomers are clearly marked as sample data with fictional contacts',
      () {
    expect(MockGroomersData.sampleGroomers.length, 4);
    for (final groomer in MockGroomersData.sampleGroomers) {
      expect(groomer.isSampleData, isTrue);
      expect(groomer.email, endsWith('.sample@groomgo.example'));
      expect(groomer.phone, startsWith('+91 90000'));
      expect(groomer.experienceYears, greaterThan(0));
      expect(groomer.rating, inInclusiveRange(1.0, 5.0));
      expect(groomer.photoAsset, isNotNull);
    }
    expect(MockGroomersData.byId('gr-1')?.name, 'Rhea Nair');
    expect(MockGroomersData.byId('missing'), isNull);
  });
}
