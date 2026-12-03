import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/core/widgets/double_back_to_exit.dart';

void main() {
  testWidgets('First back shows the toast, second back closes the app', (
    tester,
  ) async {
    var exits = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: DoubleBackToExit(child: Scaffold(body: Text('Home'))),
      ),
    );

    await tester.binding.handlePopRoute(); // 1st back
    await tester.pump();
    expect(find.text('Press back again to exit'), findsOneWidget);
    expect(exits, 0);

    await tester.binding.handlePopRoute(); // 2nd back, within 2 s
    await tester.pump();
    expect(exits, 1);
  });

  testWidgets('A slow second back only shows the toast again', (tester) async {
    var exits = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: DoubleBackToExit(
          window: Duration(milliseconds: 1),
          child: Scaffold(body: Text('Home')),
        ),
      ),
    );
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.binding.handlePopRoute(); // too late: counts as a new "first"
    await tester.pump();
    expect(exits, 0);
    expect(find.text('Press back again to exit'), findsOneWidget);
  });
}
