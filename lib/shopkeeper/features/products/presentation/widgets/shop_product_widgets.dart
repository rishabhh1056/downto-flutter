import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/price_text.dart';
import 'package:nukkad_mart/core/widgets/status_chip.dart';
import 'package:nukkad_mart/shopkeeper/features/products/domain/shop_product.dart';

/// Square product thumbnail with a placeholder when there is no photo yet.
class ShopProductThumb extends StatelessWidget {
  final ShopProduct product;
  final double size;

  const ShopProductThumb({super.key, required this.product, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: product.isActive ? 1 : 0.5,
      child: AppNetworkImage(
        url: product.primaryImage,
        width: size,
        height: size,
        borderRadius: AppRadius.mdAll,
        fallbackIcon: Icons.add_photo_alternate_outlined,
      ),
    );
  }
}

class ActiveChip extends StatelessWidget {
  final bool active;

  const ActiveChip({super.key, required this.active});

  @override
  Widget build(BuildContext context) => StatusChip(
    label: active ? 'Live' : 'Hidden',
    color: active ? AppColors.success : AppColors.textSecondary,
  );
}

/// Compact card for horizontal lists on the dashboard.
class ShopProductMiniCard extends StatelessWidget {
  final ShopProduct product;

  const ShopProductMiniCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Material(
        color: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () =>
              context.push(AppRoutes.shopkeeperEditProduct(product.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.25,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Opacity(
                      opacity: product.isActive ? 1 : 0.5,
                      child: AppNetworkImage(
                        url: product.primaryImage,
                        fallbackIcon: Icons.add_photo_alternate_outlined,
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: ActiveChip(active: product.isActive),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    PriceText(price: product.price, mrp: product.mrp),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
