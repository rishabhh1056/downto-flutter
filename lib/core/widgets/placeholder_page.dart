import 'package:flutter/material.dart';
import 'state_views.dart';

/// Generic screen for sections that are planned but not built yet
/// (e.g. Wallet, Settings). Keeps navigation complete without fake content.
class PlaceholderPage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String message;
  final Widget? illustration;

  const PlaceholderPage({
    this.illustration,
    super.key,
    required this.title,
    this.icon = Icons.hourglass_empty_rounded,
    this.message = 'This section is coming soon.',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyState(
        icon: icon,
        illustration: illustration,
        title: title,
        message: message,
      ),
    );
  }
}
