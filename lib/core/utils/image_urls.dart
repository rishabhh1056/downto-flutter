/// Keys under which the backend may return a shop's banner image(s): the
/// field is registered as `detailimage`; with several banners it may come
/// back as a list or under a plural name.
const shopBannerKeys = [
  'detailimage',
  'detailimages',
  'detailImage',
  'detailImages',
  'bannerImage',
  'bannerImages',
];

/// Every http(s) image URL found under [keys] in [json]; each value may be
/// one URL or a list of URLs. Duplicates and non-URLs (server paths) are
/// dropped, order is kept.
List<String> parseImageUrls(Map<String, dynamic> json, List<String> keys) {
  final urls = <String>[];
  void add(Object? v) {
    if (v is List) {
      v.forEach(add);
    } else if (v is Map) {
      add(v['url'] ?? v['secure_url'] ?? v['image']);
    } else {
      final s = v?.toString() ?? '';
      if (s.startsWith('http') && !urls.contains(s)) urls.add(s);
    }
  }

  for (final k in keys) {
    add(json[k]);
  }
  return urls;
}
