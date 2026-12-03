import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Wrap a screen that has nothing behind it (Home, Dashboard, Login...):
/// the first back press only shows "Press back again to exit", the second one
/// (within [window]) closes the app. Screens that have something to go back
/// to are not affected: wrap only root screens.
class DoubleBackToExit extends StatefulWidget {
  final Widget child;

  /// How long the second press counts as "again".
  final Duration window;

  const DoubleBackToExit({
    super.key,
    required this.child,
    this.window = const Duration(seconds: 2),
  });

  @override
  State<DoubleBackToExit> createState() => _DoubleBackToExitState();
}

class _DoubleBackToExitState extends State<DoubleBackToExit> {
  DateTime? _lastBack;

  void _onBack() {
    final now = DateTime.now();
    final last = _lastBack;
    if (last != null && now.difference(last) <= widget.window) {
      SystemNavigator.pop();
      return;
    }
    _lastBack = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Press back again to exit'),
          duration: widget.window,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: widget.child,
    );
  }
}
