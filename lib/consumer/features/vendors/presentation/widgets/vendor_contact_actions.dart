import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/utils/contact_launcher.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';

/// Call + WhatsApp buttons for a vendor. Numbers come from [vendor].
class VendorContactActions extends StatelessWidget {
  final Vendor vendor;
  final String? whatsAppMessage;

  const VendorContactActions({
    super.key,
    required this.vendor,
    this.whatsAppMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SecondaryButton(
            label: 'Call',
            icon: Icons.call_outlined,
            onPressed: () => ContactLauncher.call(context, vendor.phone),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: SecondaryButton(
            label: 'WhatsApp',
            icon: FontAwesomeIcons.whatsapp,
            color: AppColors.whatsapp,
            onPressed: () => ContactLauncher.whatsApp(
              context,
              vendor.whatsapp,
              message:
                  whatsAppMessage ??
                  'Hi ${vendor.shopName}, I found your shop on Nukkad Mart.',
            ),
          ),
        ),
      ],
    );
  }
}
