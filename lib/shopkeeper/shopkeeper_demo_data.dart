import 'package:nukkad_mart/core/mock/mock_images.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/domain/shop_inquiry.dart';
import 'package:nukkad_mart/shopkeeper/features/products/domain/shop_product.dart';

/// MOCK DATA — demo content for a newly registered shop so the shopkeeper
/// dashboard can be demonstrated without a backend. Picked by the shop's
/// category. Replace with API data (vendor products + received enquiries).
class ShopkeeperDemoData {
  ShopkeeperDemoData._();

  static final _base = DateTime(2026, 11, 20, 10);

  static List<ShopProduct> productsFor(String categoryId) {
    final seeds = _productSeeds[categoryId] ?? _productSeeds['electronics']!;
    return [
      for (var i = 0; i < seeds.length; i++)
        ShopProduct(
          id: 'demo_${categoryId}_$i',
          name: seeds[i].$1,
          categoryId: categoryId,
          subcategoryId: seeds[i].$2,
          price: seeds[i].$3,
          mrp: seeds[i].$4,
          description: seeds[i].$5,
          imageUrls: [MockImages.unsplash(seeds[i].$6)],
          specifications: seeds[i].$7,
          createdAt: _base.subtract(Duration(days: 3 + i)),
        ),
    ];
  }

  static List<ShopInquiry> inquiriesFor(List<ShopProduct> products) {
    if (products.isEmpty) return const [];
    ShopProduct p(int i) => products[i % products.length];
    return [
      ShopInquiry(
        id: 'demo_inq_1',
        customerName: 'Priya Verma',
        mobile: '9000000101',
        city: 'Jaipur',
        message:
            'Is "${p(0).name}" available in stock? Please share the best price and delivery time.',
        productId: p(0).id,
        productName: p(0).name,
        createdAt: _base.subtract(const Duration(hours: 2)),
      ),
      ShopInquiry(
        id: 'demo_inq_2',
        customerName: 'Amit Kumar',
        mobile: '9000000102',
        city: 'Ajmer',
        message:
            'Do you offer bulk discount for 5 units? I can visit the shop this weekend.',
        productId: p(1).id,
        productName: p(1).name,
        createdAt: _base.subtract(const Duration(hours: 20)),
      ),
      ShopInquiry(
        id: 'demo_inq_3',
        customerName: 'Neha Sharma',
        mobile: '9000000103',
        city: 'Jaipur',
        message: 'Can you share more photos and the warranty details?',
        productId: p(0).id,
        productName: p(0).name,
        createdAt: _base.subtract(const Duration(days: 2)),
        status: ShopInquiryStatus.contacted,
      ),
      ShopInquiry(
        id: 'demo_inq_4',
        customerName: 'Rahul Gupta',
        mobile: '9000000104',
        city: 'Kota',
        message: 'Thanks, I will pick it up tomorrow evening.',
        productId: p(1).id,
        productName: p(1).name,
        createdAt: _base.subtract(const Duration(days: 4)),
        status: ShopInquiryStatus.converted,
      ),
    ];
  }

  // (name, subcategoryId, price, mrp, description, imageId, specs)
  static const Map<
    String,
    List<
      (String, String?, double, double?, String, String, List<ShopProductSpec>)
    >
  >
  _productSeeds = {
    'electronics': [
      (
        'Wireless Over-Ear Headphones',
        'audio',
        3499,
        5999,
        'Noise-cancelling headphones with 30 hours of playback and soft ear cushions.',
        '1505740420928-5e560c06d30e',
        [
          ShopProductSpec('Battery', '30 hours'),
          ShopProductSpec('Warranty', '1 year'),
        ],
      ),
      (
        '5G Smartphone 8 GB / 128 GB',
        'mobiles',
        18999,
        21999,
        '6.6" 120 Hz display, 50 MP camera and 5000 mAh battery.',
        '1511707171634-5f897ff02aa9',
        [
          ShopProductSpec('RAM / Storage', '8 GB / 128 GB'),
          ShopProductSpec('Battery', '5000 mAh'),
        ],
      ),
    ],
    'fashion': [
      (
        'Cotton Crew-Neck T-Shirt',
        'men',
        499,
        799,
        '180 GSM combed cotton t-shirt, sizes S to XXL.',
        '1521572163474-6864f9cf17ab',
        [
          ShopProductSpec('Fabric', '100% cotton'),
          ShopProductSpec('Sizes', 'S - XXL'),
        ],
      ),
      (
        'Handwoven Silk Saree',
        'women',
        6800,
        8500,
        'Pure silk saree with zari border and unstitched blouse piece.',
        '1610030469983-98e550d6193c',
        [ShopProductSpec('Fabric', 'Silk'), ShopProductSpec('Length', '6.3 m')],
      ),
    ],
    'home_furniture': [
      (
        '3-Seater Fabric Sofa',
        'sofas',
        32500,
        41000,
        'Solid wood frame sofa with high-density foam and removable covers.',
        '1555041469-a586c61ea9bc',
        [
          ShopProductSpec('Frame', 'Sheesham wood'),
          ShopProductSpec('Seats', '3'),
        ],
      ),
      (
        'Ceramic Table Lamp',
        'lighting',
        1650,
        2200,
        'Warm-white table lamp with ceramic base and linen shade.',
        '1507473885765-e6ed057f782c',
        [ShopProductSpec('Height', '45 cm')],
      ),
    ],
    'beauty': [
      (
        'Daily Skincare Essentials Kit',
        'skincare',
        899,
        1299,
        'Cleanser, vitamin C serum and moisturiser for a simple daily routine.',
        '1556228578-8c89e6adf883',
        [ShopProductSpec('Skin type', 'All')],
      ),
      (
        'Handmade Lavender Soap (Pack of 4)',
        'bath',
        360,
        null,
        'Cold-process soaps with lavender oil and shea butter.',
        '1600857544200-b2f666a9a2ec',
        [ShopProductSpec('Weight', '4 x 100 g')],
      ),
    ],
    'grocery': [
      (
        'Aged Basmati Rice, 5 kg',
        'staples',
        645,
        760,
        'Extra-long grain basmati rice aged for 2 years.',
        '1586201375761-83865001e31c',
        [ShopProductSpec('Pack size', '5 kg')],
      ),
      (
        'Whole Spices Combo (6 packs)',
        'spices',
        520,
        null,
        'Cardamom, cloves, cinnamon, star anise, pepper and bay leaf.',
        '1596040033229-a9821ebd058d',
        [ShopProductSpec('Contents', '6 x 50 g')],
      ),
    ],
    'automotive': [
      (
        'Synthetic Engine Oil 5W-30, 4 L',
        'car_care',
        2350,
        2790,
        'API SP fully synthetic engine oil for petrol and diesel cars.',
        '1487754180451-c456f719a1fc',
        [ShopProductSpec('Grade', '5W-30'), ShopProductSpec('Volume', '4 L')],
      ),
      (
        'Car Battery 65 Ah',
        'spare_parts',
        5600,
        null,
        'Maintenance-free battery with 48-month warranty.',
        '1625047509248-ec889cbff17f',
        [ShopProductSpec('Warranty', '48 months')],
      ),
    ],
    'construction': [
      (
        'Cordless Drill Driver 18 V',
        'power_tools',
        4750,
        6200,
        'Brushless drill with 2 batteries and fast charger.',
        '1504148455328-c376907d081c',
        [ShopProductSpec('Voltage', '18 V')],
      ),
      (
        'Interior Emulsion Paint, 20 L',
        'paints',
        5200,
        5900,
        'Washable low-VOC interior emulsion, custom shades available.',
        '1562259949-e8e7689d7828',
        [ShopProductSpec('Volume', '20 L'), ShopProductSpec('Finish', 'Matte')],
      ),
    ],
    'sports': [
      (
        'Insulated Steel Bottle, 750 ml',
        'fitness_gear',
        699,
        999,
        'Keeps drinks cold for 24 hours and hot for 12 hours.',
        '1602143407151-7111542de6e8',
        [ShopProductSpec('Capacity', '750 ml')],
      ),
      (
        'Everyday Running Sneakers',
        'fitness_gear',
        3299,
        4999,
        'Breathable mesh running shoes with foam midsole.',
        '1600185365483-26d7a4cc7519',
        [ShopProductSpec('Sizes', 'UK 5 - 11')],
      ),
    ],
  };
}
