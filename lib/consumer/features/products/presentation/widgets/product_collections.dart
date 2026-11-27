import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product.dart';
import 'product_card.dart';

/// Grid delegate that sizes tiles so the square image + info block never overflow.
SliverGridDelegate productGridDelegate(
  BuildContext context, {
  double horizontalPadding = AppSpacing.screen,
}) {
  final width = MediaQuery.sizeOf(context).width;
  final columns = width >= 900 ? 4 : (width >= 600 ? 3 : 2);
  final tileWidth =
      (width - horizontalPadding * 2 - AppSpacing.gridGap * (columns - 1)) /
      columns;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columns,
    mainAxisSpacing: AppSpacing.gridGap,
    crossAxisSpacing: AppSpacing.gridGap,
    mainAxisExtent: tileWidth + ProductCard.infoHeight,
  );
}

/// Sliver grid of product cards with the standard screen padding.
class ProductSliverGrid extends StatelessWidget {
  final List<Product> products;

  const ProductSliverGrid({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: AppSpacing.screenPadding,
      sliver: SliverGrid(
        gridDelegate: productGridDelegate(context),
        delegate: SliverChildBuilderDelegate(
          (context, i) => ProductCard(product: products[i]),
          childCount: products.length,
        ),
      ),
    );
  }
}

/// Horizontally scrolling row of product cards.
class HorizontalProductList extends StatelessWidget {
  final List<Product> products;
  final double cardWidth;

  const HorizontalProductList({
    super.key,
    required this.products,
    this.cardWidth = 160,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: cardWidth + ProductCard.infoHeight + 2,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screenPadding,
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.gridGap),
        itemBuilder: (context, i) =>
            ProductCard(product: products[i], width: cardWidth),
      ),
    );
  }
}
