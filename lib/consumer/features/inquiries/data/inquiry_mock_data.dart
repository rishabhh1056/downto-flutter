import 'package:nukkad_mart/core/mock/mock_images.dart';
import 'package:nukkad_mart/consumer/features/inquiries/domain/inquiry.dart';

/// MOCK DATA — sample past inquiries so "My Inquiries" shows every status.
class InquiryMockData {
  InquiryMockData._();

  static List<Inquiry> seed() => [
    Inquiry(
      id: 'inq_1004',
      productId: 'p_sofa',
      productName: '3-Seater Fabric Sofa',
      productImage: MockImages.unsplash('1555041469-a586c61ea9bc'),
      productPrice: 32500,
      vendorId: 'v_urban_nest',
      vendorName: 'Urban Nest Furniture',
      customerName: 'Rohit Sharma',
      mobile: '9876500000',
      city: 'Jaipur',
      message:
          'Is this available in a darker grey fabric? Please share delivery charges to Jaipur.',
      createdAt: DateTime(2026, 11, 16, 18, 20),
      status: InquiryStatus.newInquiry,
    ),
    Inquiry(
      id: 'inq_1003',
      productId: 'p_smartphone',
      productName: '5G Smartphone, 8 GB RAM / 128 GB',
      productImage: MockImages.unsplash('1511707171634-5f897ff02aa9'),
      productPrice: 18999,
      vendorId: 'v_balaji',
      vendorName: 'Shree Balaji Electronics',
      customerName: 'Rohit Sharma',
      mobile: '9876500000',
      city: 'Jaipur',
      message:
          'Do you have the blue colour in stock? Any exchange offer on my old phone?',
      createdAt: DateTime(2026, 11, 12, 11, 5),
      status: InquiryStatus.contacted,
    ),
    Inquiry(
      id: 'inq_1002',
      productId: 'p_saree',
      productName: 'Handwoven Banarasi Silk Saree',
      productImage: MockImages.unsplash('1610030469983-98e550d6193c'),
      productPrice: 6800,
      vendorId: 'v_vastra',
      vendorName: 'Vastra Ethnic House',
      customerName: 'Rohit Sharma',
      mobile: '9876500000',
      city: 'Jaipur',
      message:
          'Looking for 3 sarees in similar design for a wedding. Please share more colours.',
      createdAt: DateTime(2026, 11, 3, 16, 40),
      status: InquiryStatus.converted,
    ),
    Inquiry(
      id: 'inq_1001',
      productId: 'p_car_battery',
      productName: 'Car Battery 65 Ah',
      productImage: MockImages.unsplash('1625047509248-ec889cbff17f'),
      productPrice: 5600,
      vendorId: 'v_speedline',
      vendorName: 'Speedline Auto Parts',
      customerName: 'Rohit Sharma',
      mobile: '9876500000',
      city: 'Jaipur',
      message:
          'Need a battery for Maruti Dzire 2019. Do you deliver to Jaipur?',
      createdAt: DateTime(2026, 10, 28, 10, 15),
      status: InquiryStatus.rejected,
    ),
  ];
}
