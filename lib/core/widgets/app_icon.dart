import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Icon that accepts a Material [IconData] or a Font Awesome brand icon
/// ([FaIconData], e.g. the real WhatsApp / Instagram logos).
class AppIcon extends StatelessWidget {
  final Object icon;
  final double? size;
  final Color? color;

  const AppIcon(this.icon, {super.key, this.size, this.color});

  @override
  Widget build(BuildContext context) => icon is FaIconData
      ? FaIcon(icon as FaIconData, size: size, color: color)
      : Icon(icon as IconData, size: size, color: color);
}
