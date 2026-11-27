import 'package:nukkad_mart/consumer/features/reels/domain/reel.dart';
import 'package:nukkad_mart/core/mock/mock_images.dart';

/// MOCK DATA — demo reels.
///
/// The video files are public sample clips (not real shop content) used only
/// to demonstrate the vertical player. Real reels will be uploaded by
/// shopkeepers and served by the backend / CDN.
class ReelMockData {
  ReelMockData._();

  static final List<Reel> reels = [
    Reel(
      id: 'r_vastra_saree',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      posterUrl: MockImages.unsplash(
        '1610030469983-98e550d6193c',
        w: 720,
        h: 1280,
      ),
      caption:
          'New festive Banarasi collection just arrived. Custom wedding orders open.',
      vendorId: 'v_vastra',
      vendorName: 'Vastra Ethnic House',
      vendorCategory: 'Fashion',
      vendorCity: 'Varanasi',
      vendorVerified: true,
      productId: 'p_saree',
      productName: 'Handwoven Banarasi Silk Saree',
      productPrice: 6800,
    ),
    Reel(
      id: 'r_balaji_audio',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      posterUrl: MockImages.unsplash(
        '1505740420928-5e560c06d30e',
        w: 720,
        h: 1280,
      ),
      caption:
          'Noise-cancelling headphones demo in store. Walk in for a free trial!',
      vendorId: 'v_balaji',
      vendorName: 'Shree Balaji Electronics',
      vendorCategory: 'Electronics',
      vendorCity: 'Jaipur',
      vendorVerified: true,
      productId: 'p_headphones',
      productName: 'Wireless Over-Ear Headphones with ANC',
      productPrice: 3499,
    ),
    Reel(
      id: 'r_glow_skincare',
      videoUrl:
          'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
      posterUrl: MockImages.unsplash(
        '1556228578-8c89e6adf883',
        w: 720,
        h: 1280,
      ),
      caption: 'Our 3-step daily skincare routine. Paraben-free, made in Pune.',
      vendorId: 'v_glow',
      vendorName: 'Glow Naturals',
      vendorCategory: 'Beauty',
      vendorCity: 'Pune',
      productId: 'p_skincare_set',
      productName: 'Daily Skincare Essentials Kit',
      productPrice: 899,
    ),
    Reel(
      id: 'r_urban_nest',
      videoUrl:
          'https://test-videos.co.uk/vids/jellyfish/mp4/h264/360/Jellyfish_360_10s_1MB.mp4',
      posterUrl: MockImages.unsplash(
        '1555041469-a586c61ea9bc',
        w: 720,
        h: 1280,
      ),
      caption:
          'Showroom tour: sofas, accent chairs and lighting. Custom sizes available.',
      vendorId: 'v_urban_nest',
      vendorName: 'Urban Nest Furniture',
      vendorCategory: 'Home & Furniture',
      vendorCity: 'Bengaluru',
      vendorVerified: true,
    ),
    Reel(
      id: 'r_annapurna',
      videoUrl: 'https://download.samplelib.com/mp4/sample-10s.mp4',
      posterUrl: MockImages.unsplash(
        '1596040033229-a9821ebd058d',
        w: 720,
        h: 1280,
      ),
      caption:
          'Fresh whole spices from Kerala, packed daily. Bulk orders for restaurants.',
      vendorId: 'v_annapurna',
      vendorName: 'Annapurna Kirana & Spices',
      vendorCategory: 'Grocery',
      vendorCity: 'Indore',
      vendorVerified: true,
      productId: 'p_whole_spices',
      productName: 'Whole Spices Combo (6 packs)',
      productPrice: 520,
    ),
    Reel(
      id: 'r_balaji_watch',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      posterUrl: MockImages.unsplash(
        '1546868871-7041f2a55e12',
        w: 720,
        h: 1280,
      ),
      caption:
          'AMOLED calling smartwatch now in stock. Try it at our Malviya Nagar store.',
      vendorId: 'v_balaji',
      vendorName: 'Shree Balaji Electronics',
      vendorCategory: 'Electronics',
      vendorCity: 'Jaipur',
      vendorVerified: true,
      productId: 'p_smartwatch_amoled',
      productName: 'AMOLED Smartwatch with Calling',
      productPrice: 4999,
    ),
    Reel(
      id: 'r_balaji_laptop',
      videoUrl:
          'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
      posterUrl: MockImages.unsplash(
        '1496181133206-80ce9b88a853',
        w: 720,
        h: 1280,
      ),
      caption: 'Student laptop offers this week. GST bill and 1-year warranty.',
      vendorId: 'v_balaji',
      vendorName: 'Shree Balaji Electronics',
      vendorCategory: 'Electronics',
      vendorCity: 'Jaipur',
      vendorVerified: true,
      productId: 'p_laptop',
      productName: 'Thin & Light Laptop, 14" FHD',
      productPrice: 54990,
    ),
    Reel(
      id: 'r_sakhi_lipstick',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      posterUrl: MockImages.unsplash(
        '1586495777744-4413f21062fa',
        w: 720,
        h: 1280,
      ),
      caption: 'New matte lipstick shades for the wedding season.',
      vendorId: 'v_sakhi_beauty',
      vendorName: 'Sakhi Beauty Store',
      vendorCategory: 'Beauty',
      vendorCity: 'Jaipur',
      vendorVerified: true,
      productId: 'p_sb_lipstick',
      productName: 'Liquid Matte Lipstick, Set of 3',
      productPrice: 699,
    ),
    Reel(
      id: 'r_mobile_point',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      posterUrl: MockImages.unsplash(
        '1511707171634-5f897ff02aa9',
        w: 720,
        h: 1280,
      ),
      caption:
          'Exchange your old phone for a new 5G phone. Visit us in Vijay Nagar.',
      vendorId: 'v_mobile_point',
      vendorName: 'Mobile Point Gallery',
      vendorCategory: 'Electronics',
      vendorCity: 'Indore',
      vendorVerified: true,
      productId: 'p_mp_phone',
      productName: '5G Smartphone, 6 GB RAM / 128 GB',
      productPrice: 14999,
    ),
  ];
}
