import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/core/location/distance.dart';
import 'package:nukkad_mart/core/location/location_permission.dart';
import 'package:nukkad_mart/core/widgets/location_gate.dart';

/// Scripted location state: [status] is what the phone currently reports;
/// [afterRequest] is what the permission dialog results in.
class _FakeLocation implements LocationService {
  LocationStatus status;
  LocationStatus afterRequest;
  int appSettingsOpened = 0;
  int locationSettingsOpened = 0;

  _FakeLocation(this.status, {this.afterRequest = LocationStatus.granted});

  @override
  Future<LocationStatus> check() async => status;

  @override
  Future<LocationStatus> request() async => status = afterRequest;

  GeoPoint? point;

  @override
  Future<GeoPoint?> currentPoint() async => point;

  @override
  Future<void> openAppSettings() async => appSettingsOpened++;

  @override
  Future<void> openLocationSettings() async => locationSettingsOpened++;
}

Future<void> _pump(WidgetTester tester, _FakeLocation fake) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [locationServiceProvider.overrideWithValue(fake)],
      child: const MaterialApp(
        home: LocationGate(child: Scaffold(body: Text('APP CONTENT'))),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('Allowed: the app opens', (tester) async {
    await _pump(tester, _FakeLocation(LocationStatus.granted));
    expect(find.text('APP CONTENT'), findsOneWidget);
    expect(find.text('Allow location access'), findsNothing);
  });

  testWidgets('Not allowed yet: permission screen, no way past it', (
    tester,
  ) async {
    final fake = _FakeLocation(LocationStatus.denied);
    await _pump(tester, fake);

    expect(find.text('APP CONTENT'), findsNothing);
    expect(find.text('Allow location access'), findsOneWidget);
    expect(find.text('Allow location'), findsOneWidget);

    // Allowing in the system dialog lets the user in.
    await tester.tap(find.text('Allow location'));
    await tester.pump();
    await tester.pump();
    expect(find.text('APP CONTENT'), findsOneWidget);
  });

  testWidgets('Refused again: the screen stays', (tester) async {
    final fake = _FakeLocation(
      LocationStatus.denied,
      afterRequest: LocationStatus.deniedForever,
    );
    await _pump(tester, fake);
    await tester.tap(find.text('Allow location'));
    await tester.pump();
    await tester.pump();

    expect(find.text('APP CONTENT'), findsNothing);
    // Now only the app settings can help: the screen says so.
    expect(find.text('Location access is blocked'), findsOneWidget);
    expect(find.text('Open app settings'), findsOneWidget);
  });

  testWidgets('"Don\'t ask again": opens the app settings', (tester) async {
    final fake = _FakeLocation(LocationStatus.deniedForever);
    await _pump(tester, fake);
    expect(find.text('Location access is blocked'), findsOneWidget);

    await tester.tap(find.text('Open app settings'));
    await tester.pump();
    expect(fake.appSettingsOpened, 1);
    expect(find.text('APP CONTENT'), findsNothing);
  });

  testWidgets('Phone location switched off: opens the location settings', (
    tester,
  ) async {
    final fake = _FakeLocation(LocationStatus.serviceOff);
    await _pump(tester, fake);
    expect(find.text('Turn on your location'), findsOneWidget);

    await tester.tap(find.text('Turn on location'));
    await tester.pump();
    expect(fake.locationSettingsOpened, 1);
  });

  testWidgets('Coming back from the settings re-checks automatically', (
    tester,
  ) async {
    final fake = _FakeLocation(LocationStatus.deniedForever);
    await _pump(tester, fake);
    expect(find.text('APP CONTENT'), findsNothing);

    // The user allowed it in the settings and returns to the app.
    fake.status = LocationStatus.granted;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(find.text('APP CONTENT'), findsOneWidget);
  });

  testWidgets('Manual "check again" works too', (tester) async {
    final fake = _FakeLocation(LocationStatus.serviceOff);
    await _pump(tester, fake);
    fake.status = LocationStatus.granted;
    await tester.tap(find.textContaining('check again'));
    await tester.pump();
    await tester.pump();
    expect(find.text('APP CONTENT'), findsOneWidget);
  });

  testWidgets('A platform without location never locks the user out', (
    tester,
  ) async {
    await _pump(tester, _FakeLocation(LocationStatus.unknown));
    expect(find.text('APP CONTENT'), findsOneWidget);
  });
}
