import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the dialer, WhatsApp, maps, websites and Instagram.
/// Numbers / addresses / links always come from data (vendor model) — never
/// hard-coded here.
class ContactLauncher {
  ContactLauncher._();

  static String _digits(String phone) {
    final d = phone.replaceAll(RegExp(r'\D'), '');
    return d.length == 10 ? '91$d' : d;
  }

  static Future<void> call(BuildContext context, String phone) async {
    final ok = await _launch(Uri(scheme: 'tel', path: '+${_digits(phone)}'));
    if (!ok && context.mounted) {
      _fail(context, 'Unable to open the dialer on this device');
    }
  }

  static Future<void> whatsApp(
    BuildContext context,
    String phone, {
    String? message,
  }) async {
    final uri = Uri.https('wa.me', '/${_digits(phone)}', {
      if (message != null && message.isNotEmpty) 'text': message,
    });
    final ok = await _launch(uri);
    if (!ok && context.mounted) _fail(context, 'Unable to open WhatsApp');
  }

  /// Directions to a shop. With exact coordinates ([latitude] / [longitude],
  /// from the shop's registration) Google Maps starts the route from the
  /// user's position to that exact point; without them it searches [query].
  static Future<void> directions(
    BuildContext context,
    String query, {
    double? latitude,
    double? longitude,
  }) async {
    final uri = (latitude != null && longitude != null)
        ? Uri.https('www.google.com', '/maps/dir/', {
            'api': '1',
            'destination': '$latitude,$longitude',
            'travelmode': 'driving',
          })
        : Uri.https('www.google.com', '/maps/search/', {
            'api': '1',
            'query': query,
          });
    final ok = await _launch(uri);
    if (!ok && context.mounted) _fail(context, 'Unable to open maps');
  }

  static Future<void> website(BuildContext context, String url) async {
    final uri = Uri.tryParse(url.startsWith('http') ? url : 'https://$url');
    final ok = uri != null && await _launch(uri);
    if (!ok && context.mounted) _fail(context, 'Unable to open the website');
  }

  /// [handle] is a full link (as the API stores it) or a bare @handle.
  static Future<void> instagram(BuildContext context, String handle) async {
    final h = handle.trim();
    final uri = h.contains('/') || h.contains('.')
        ? Uri.tryParse(h.startsWith('http') ? h : 'https://$h')
        : Uri.https('www.instagram.com', '/${h.replaceFirst('@', '')}/');
    if (uri == null) {
      _fail(context, 'Unable to open Instagram');
      return;
    }
    final ok = await _launch(uri);
    if (!ok && context.mounted) _fail(context, 'Unable to open Instagram');
  }

  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static void _fail(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
