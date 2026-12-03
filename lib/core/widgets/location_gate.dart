import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/location/location_permission.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_logo.dart';

/// Shows [child] only while location access is on. Otherwise the user sees a
/// full-screen explanation with the one action that fixes their situation
/// (allow / open app settings / turn on location) - there is no way to skip
/// it, because nearby shops, distances and directions depend on it.
/// The state is re-checked every time the app returns from the settings.
class LocationGate extends ConsumerStatefulWidget {
  final Widget child;

  const LocationGate({super.key, required this.child});

  @override
  ConsumerState<LocationGate> createState() => _LocationGateState();
}

class _LocationGateState extends ConsumerState<LocationGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the app settings / location switch: look again.
    if (state == AppLifecycleState.resumed) {
      ref.read(locationStatusProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(locationStatusProvider);
    return status.when(
      // While checking, keep showing the app (the check takes a moment).
      loading: () => widget.child,
      // Never lock the user out because the check itself failed.
      error: (_, _) => widget.child,
      data: (s) => switch (s) {
        LocationStatus.granted || LocationStatus.unknown => widget.child,
        _ => LocationPermissionScreen(status: s),
      },
    );
  }
}

/// The explanation + the single next step for [status].
class LocationPermissionScreen extends ConsumerStatefulWidget {
  final LocationStatus status;

  const LocationPermissionScreen({super.key, required this.status});

  @override
  ConsumerState<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState
    extends ConsumerState<LocationPermissionScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(locationStatusProvider.notifier);
    final service = ref.read(locationServiceProvider);

    final (icon, title, message, button, onPressed) = switch (widget.status) {
      LocationStatus.deniedForever => (
        Icons.location_disabled_rounded,
        'Location access is blocked',
        'Location was turned off for Nukkad Mart. Open the app settings, '
            'choose Permissions › Location and select "Allow", then come back.',
        'Open app settings',
        () => _run(service.openAppSettings),
      ),
      LocationStatus.serviceOff => (
        Icons.location_searching_rounded,
        'Turn on your location',
        'Your phone\'s location is switched off. Turn it on so we can show '
            'which shops are near you.',
        'Turn on location',
        () => _run(service.openLocationSettings),
      ),
      _ => (
        Icons.location_on_rounded,
        'Allow location access',
        'Nukkad Mart needs your location to work. Tap the button and choose '
            '"While using the app".',
        'Allow location',
        () => _run(notifier.request),
      ),
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(height: 34),
                const SizedBox(height: AppSpacing.xxl),
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 48, color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                const _Benefit(
                  icon: Icons.storefront_outlined,
                  text: 'Find shops near you',
                ),
                const _Benefit(
                  icon: Icons.straighten_rounded,
                  text: 'See how far each shop is',
                ),
                const _Benefit(
                  icon: Icons.directions_rounded,
                  text: 'Get directions to the shop',
                ),
                const SizedBox(height: AppSpacing.xxl),
                PrimaryButton(
                  label: button,
                  isLoading: _busy,
                  onPressed: onPressed,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: _busy ? null : notifier.refresh,
                  child: const Text('I\'ve done it - check again'),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'We only use your location while the app is open, '
                  'and never share it.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Benefit({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),
        ],
      ),
    );
  }
}
