import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';

enum PriceTextSize { small, large }

/// Selling price, struck-through MRP and discount percentage.
class PriceText extends StatelessWidget {
  final num price;
  final num? mrp;
  final PriceTextSize size;

  const PriceText({
    super.key,
    required this.price,
    this.mrp,
    this.size = PriceTextSize.small,
  });

  @override
  Widget build(BuildContext context) {
    final large = size == PriceTextSize.large;
    final discount = Formatters.discountPercent(price, mrp);

    final parts = <Widget>[
      Text(
        Formatters.inr(price),
        style: AppTextStyles.price.copyWith(fontSize: large ? 22 : 15),
      ),
      if (discount != null) ...[
        Text(
          Formatters.inr(mrp!),
          style: AppTextStyles.bodySmall.copyWith(
            fontSize: large ? 14 : 11.5,
            color: AppColors.textMuted,
            decoration: TextDecoration.lineThrough,
            decorationColor: AppColors.textMuted,
          ),
        ),
        Text(
          '$discount% off',
          style: AppTextStyles.bodySmall.copyWith(
            fontSize: large ? 14 : 11.5,
            color: AppColors.success,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ];

    if (large) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 8,
        children: parts,
      );
    }
    // Cards have a fixed height: keep the price on one line and scale down if needed.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          for (var i = 0; i < parts.length; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            parts[i],
          ],
        ],
      ),
    );
  }
}
