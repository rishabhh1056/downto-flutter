/// MOCK ONLY — builds image URLs for demo data. Real images will come from
/// the backend / CDN; nothing outside `*_mock_data.dart` files should use this.
class MockImages {
  MockImages._();

  static String unsplash(String photoId, {int w = 600, int h = 600}) =>
      'https://images.unsplash.com/photo-$photoId?auto=format&fit=crop&w=$w&h=$h&q=75';

  static String banner(String photoId) => unsplash(photoId, w: 1200, h: 540);
}
