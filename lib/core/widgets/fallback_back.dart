import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// For screens that can be the only page on the stack (opened with `go`, from
/// a notification or after a flow finished): back then goes to [fallback]
/// instead of closing the app. When there is a page behind, back works as
/// usual.
class FallbackBackScope extends StatelessWidget {
  final String fallback;
  final Widget child;

  const FallbackBackScope({
    super.key,
    required this.fallback,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final canPop = context.canPop();
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(fallback);
      },
      child: child,
    );
  }
}

/// App-bar back arrow for the same case: null (the normal arrow) when there is
/// a page behind, otherwise an arrow that goes to [fallback].
Widget? fallbackBackButton(BuildContext context, String fallback) =>
    context.canPop() ? null : BackButton(onPressed: () => context.go(fallback));
