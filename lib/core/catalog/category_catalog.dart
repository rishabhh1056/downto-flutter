import 'package:nukkad_mart/core/mock/mock_images.dart';
import 'package:nukkad_mart/core/catalog/category.dart';

/// Shared category catalogue (used by Consumer and Shopkeeper).
/// MOCK DATA — will come from the categories API once the backend is available.
class CategoryCatalog {
  CategoryCatalog._();

  static final List<Category> categories = [
    Category(
      id: 'electronics',
      name: 'Electronics',
      iconKey: 'electronics',
      imageUrl: MockImages.unsplash(
        '1505740420928-5e560c06d30e',
        w: 300,
        h: 300,
      ),
      subcategories: [
        Subcategory(id: 'mobiles', name: 'Mobiles'),
        Subcategory(id: 'laptops', name: 'Laptops'),
        Subcategory(id: 'audio', name: 'Audio'),
        Subcategory(id: 'wearables', name: 'Wearables'),
        Subcategory(id: 'cameras', name: 'Cameras'),
        Subcategory(id: 'appliances', name: 'Appliances'),
      ],
    ),
    Category(
      id: 'fashion',
      name: 'Fashion',
      iconKey: 'fashion',
      imageUrl: MockImages.unsplash(
        '1610030469983-98e550d6193c',
        w: 300,
        h: 300,
      ),
      subcategories: [
        Subcategory(id: 'men', name: 'Men'),
        Subcategory(id: 'women', name: 'Women'),
        Subcategory(id: 'footwear', name: 'Footwear'),
        Subcategory(id: 'accessories', name: 'Accessories'),
      ],
    ),
    Category(
      id: 'home_furniture',
      name: 'Home & Furniture',
      iconKey: 'home',
      imageUrl: MockImages.unsplash(
        '1586023492125-27b2c045efd7',
        w: 300,
        h: 300,
      ),
      subcategories: [
        Subcategory(id: 'sofas', name: 'Sofas'),
        Subcategory(id: 'chairs', name: 'Chairs & Stools'),
        Subcategory(id: 'lighting', name: 'Lighting'),
      ],
    ),
    Category(
      id: 'beauty',
      name: 'Beauty',
      iconKey: 'beauty',
      imageUrl: MockImages.unsplash('1556228578-8c89e6adf883', w: 300, h: 300),
      subcategories: [
        Subcategory(id: 'skincare', name: 'Skincare'),
        Subcategory(id: 'makeup', name: 'Makeup'),
        Subcategory(id: 'bath', name: 'Bath & Body'),
      ],
    ),
    Category(
      id: 'grocery',
      name: 'Grocery',
      iconKey: 'grocery',
      imageUrl: MockImages.unsplash(
        '1596040033229-a9821ebd058d',
        w: 300,
        h: 300,
      ),
      subcategories: [
        Subcategory(id: 'staples', name: 'Rice & Staples'),
        Subcategory(id: 'spices', name: 'Spices & Masala'),
        Subcategory(id: 'beverages', name: 'Tea & Beverages'),
      ],
    ),
    Category(
      id: 'automotive',
      name: 'Automotive',
      iconKey: 'automotive',
      imageUrl: MockImages.unsplash(
        '1487754180451-c456f719a1fc',
        w: 300,
        h: 300,
      ),
      subcategories: [
        Subcategory(id: 'car_care', name: 'Oils & Car Care'),
        Subcategory(id: 'spare_parts', name: 'Spare Parts'),
        Subcategory(id: 'two_wheelers', name: 'Two Wheelers'),
      ],
    ),
    Category(
      id: 'construction',
      name: 'Construction',
      iconKey: 'construction',
      imageUrl: MockImages.unsplash(
        '1504148455328-c376907d081c',
        w: 300,
        h: 300,
      ),
      subcategories: [
        Subcategory(id: 'power_tools', name: 'Power Tools'),
        Subcategory(id: 'hand_tools', name: 'Hand Tools'),
        Subcategory(id: 'paints', name: 'Paints'),
      ],
    ),
    Category(
      id: 'sports',
      name: 'Sports & Fitness',
      iconKey: 'sports',
      imageUrl: MockImages.unsplash(
        '1602143407151-7111542de6e8',
        w: 300,
        h: 300,
      ),
      subcategories: [Subcategory(id: 'fitness_gear', name: 'Fitness Gear')],
    ),
  ];
}
