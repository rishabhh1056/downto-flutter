import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/core/location/distance.dart';

void main() {
  test('Distance text: "900 m", "1 km 900 m", "2 km"', () {
    expect(Distance.format(900), '900 m');
    expect(Distance.format(1900), '1 km 900 m');
    expect(Distance.format(2000), '2 km');
    expect(Distance.format(1904), '1 km 900 m'); // rounded to 10 m
    expect(Distance.format(12340), '12 km 300 m'); // 100 m steps from 10 km
    expect(Distance.format(250000), '250 km');
    expect(Distance.format(3), '10 m');
  });

  test('Haversine: Connaught Place -> India Gate is about 2.5 km', () {
    final m = Distance.meters(
      (lat: 28.6315, lng: 77.2167),
      (lat: 28.6129, lng: 77.2295),
    );
    expect(m, inInclusiveRange(2200, 2800));
    expect(Distance.meters((lat: 28.6, lng: 77.2), (lat: 28.6, lng: 77.2)), 0);
  });
}
