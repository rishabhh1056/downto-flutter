import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';

/// One colour a shopkeeper can pick for the shop.
class ShopThemeOption {
  final String name;
  final String hex;

  const ShopThemeOption(this.name, this.hex);

  Color get color => ShopTheme.parse(hex)!;
}

/// A shop's brand colour, turned into the colours the UI needs.
///
/// The shopkeeper picks ONE colour at registration (sent to the backend as a
/// `#RRGGBB` string). It is used as the shop card background (a soft tint)
/// and as the accent of the shop page. Colours are always kept soft / mid-tone:
/// a dark value from the server is lightened, so a shop can never end up with
/// a heavy dark card.
class ShopTheme {
  /// Main brand colour (never dark) — chips, highlights, avatar text.
  final Color accent;

  /// Very light tint of [accent]: card and page background.
  final Color background;

  /// A bit stronger tint than [background]: shop page header block.
  final Color header;

  /// Slightly stronger tint: card border, dividers.
  final Color border;

  /// Readable text/icon colour on top of [accent].
  final Color onAccent;

  const ShopTheme._({
    required this.accent,
    required this.background,
    required this.header,
    required this.border,
    required this.onAccent,
  });

  /// Colours offered at registration / edit: all soft or mid-tone, so the
  /// tinted card and the page stay light and readable (no dark colours).
  static const List<ShopThemeOption> palette = [
    ShopThemeOption('Sky blue', '#4A90E2'),
    ShopThemeOption('Rose', '#E24A84'),
    ShopThemeOption('Mint', '#2FBF9B'),
    ShopThemeOption('Amber', '#F5A623'),
    ShopThemeOption('Lavender', '#9B6BE0'),
    ShopThemeOption('Coral', '#FF7A59'),
    ShopThemeOption('Teal', '#26B5C9'),
    ShopThemeOption('Leaf', '#7CB342'),
    ShopThemeOption('Periwinkle', '#6C7BE8'),
    ShopThemeOption('Peach', '#EF8A3C'),
  ];

  /// First palette colour: preselected for a new shop.
  static String get defaultHex => palette.first.hex;

  /// `#RRGGBB` / `RRGGBB` -> Color, or null when not a valid hex colour.
  static Color? parse(String? hex) {
    if (hex == null) return null;
    final h = hex.trim().replaceFirst('#', '');
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(h)) return null;
    return Color(0xFF000000 | int.parse(h, radix: 16));
  }

  /// Normalised `#RRGGBB` (upper case) or null.
  static String? normalize(String? hex) {
    final c = parse(hex);
    if (c == null) return null;
    final rgb = c.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  /// Theme for [hex], or null when the shop has no (valid) colour: callers
  /// then keep the default look.
  static ShopTheme? fromHex(String? hex) {
    final base = parse(hex);
    if (base == null) return null;

    // Keep the colour soft: never dark, never neon.
    final hsl = HSLColor.fromColor(base);
    final accent = hsl
        .withLightness(hsl.lightness.clamp(0.48, 0.72))
        .withSaturation(hsl.saturation.clamp(0.0, 0.85))
        .toColor();

    return ShopTheme._(
      accent: accent,
      background: Color.alphaBlend(
        accent.withValues(alpha: 0.10),
        Colors.white,
      ),
      header: Color.alphaBlend(accent.withValues(alpha: 0.18), Colors.white),
      border: Color.alphaBlend(accent.withValues(alpha: 0.30), Colors.white),
      onAccent: accent.computeLuminance() > 0.45
          ? AppColors.textPrimary
          : Colors.white,
    );
  }
}
