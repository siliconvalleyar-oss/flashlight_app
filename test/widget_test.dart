import 'package:flashlight_app/controllers/flash_controller.dart';
import 'package:flashlight_app/ui/screens/home_screen.dart';
import 'package:flashlight_app/ui/widgets/flash_toggle_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

Future<void> pumpHome(WidgetTester tester, FakeFlashService flash) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<FlashController>(
      create: (_) => FlashController(
        flashService: flash,
        permissionService: FakePermissionService(true),
        stateStore: InMemoryStateStore(),
      ),
      child: const MaterialApp(home: HomeScreen()),
    ),
  );
}

void main() {
  testWidgets('starts in OFF state with dim styling', (tester) async {
    final flash = FakeFlashService();
    await pumpHome(tester, flash);
    await tester.pumpAndSettle();

    expect(find.text('OFF'), findsOneWidget);
    expect(find.byIcon(Icons.lightbulb_outlined), findsOneWidget);
    expect(find.byType(FlashToggleButton), findsOneWidget);
  });

  testWidgets('tapping the button turns the torch ON', (tester) async {
    final flash = FakeFlashService();
    await pumpHome(tester, flash);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FlashToggleButton));
    await tester.pumpAndSettle();

    expect(flash.turnOnCalls, 1);
    expect(find.text('ON'), findsOneWidget);
    expect(find.byIcon(Icons.lightbulb), findsOneWidget);
  });

  testWidgets('tapping again turns the torch OFF', (tester) async {
    final flash = FakeFlashService();
    await pumpHome(tester, flash);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FlashToggleButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FlashToggleButton));
    await tester.pumpAndSettle();

    expect(flash.turnOffCalls, 1);
    expect(find.text('OFF'), findsOneWidget);
  });
}
