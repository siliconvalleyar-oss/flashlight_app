import 'package:flashlight_app/controllers/flash_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

FlashController buildController({
  FakeFlashService? flash,
  FakePermissionService? permissions,
  InMemoryStateStore? store,
}) {
  return FlashController(
    flashService: flash ?? FakeFlashService(),
    permissionService: permissions ?? FakePermissionService(true),
    stateStore: store ?? InMemoryStateStore(),
  );
}

void main() {
  group('FlashController', () {
    test(
      'loadInitialState reads the persisted state and availability',
      () async {
        final flash = FakeFlashService();
        final store = InMemoryStateStore()..value = true;
        final controller = buildController(flash: flash, store: store);

        await controller.loadInitialState();

        expect(controller.isOn, isTrue);
        expect(controller.torchAvailable, isTrue);
        expect(controller.errorMessage, isNull);
      },
    );

    test('toggle turns the torch on and persists state', () async {
      final flash = FakeFlashService();
      final store = InMemoryStateStore();
      final controller = buildController(flash: flash, store: store);

      await controller.loadInitialState();
      await controller.toggle();

      expect(flash.turnOnCalls, 1);
      expect(controller.isOn, isTrue);
      expect(store.value, isTrue);
      expect(controller.errorMessage, isNull);
    });

    test('toggle turns off after being on', () async {
      final flash = FakeFlashService();
      final store = InMemoryStateStore();
      final controller = buildController(flash: flash, store: store);

      await controller.toggle(); // on
      await controller.toggle(); // off

      expect(flash.turnOnCalls, 1);
      expect(flash.turnOffCalls, 1);
      expect(controller.isOn, isFalse);
      expect(store.value, isFalse);
    });

    test('toggle reports an error when no torch is available', () async {
      final flash = FakeFlashService(available: false);
      final store = InMemoryStateStore();
      final controller = buildController(flash: flash, store: store);

      await controller.toggle();

      expect(controller.torchAvailable, isFalse);
      expect(controller.errorMessage, contains('No flashlight'));
      expect(flash.turnOnCalls, 0);
      expect(controller.isOn, isFalse);
      expect(store.value, isFalse);
    });

    test('toggle does not turn on when camera permission is denied', () async {
      final flash = FakeFlashService();
      final store = InMemoryStateStore();
      final controller = buildController(
        flash: flash,
        permissions: FakePermissionService(false),
        store: store,
      );

      await controller.toggle();

      expect(flash.turnOnCalls, 0);
      expect(controller.isOn, isFalse);
      expect(store.value, isFalse);
      expect(controller.errorMessage, contains('permission'));
    });

    test('toggle keeps state unchanged when hardware fails', () async {
      final flash = FakeFlashService(failOnTurnOn: true);
      final store = InMemoryStateStore();
      final controller = buildController(flash: flash, store: store);

      await controller.toggle();

      expect(controller.isOn, isFalse);
      expect(store.value, isFalse);
      expect(controller.errorMessage, contains('hardware failure'));
    });

    test('syncFromStore adopts external changes made by the QS tile', () async {
      final store = InMemoryStateStore()..value = false;
      final controller = buildController(store: store);

      await controller.loadInitialState();
      // Simulates the Android tile toggling the torch while app is hidden.
      store.value = true;

      await controller.syncFromStore();

      expect(controller.isOn, isTrue);
    });

    test('toggle notifies listeners while busy and when finished', () async {
      final controller = buildController();
      await controller.loadInitialState();

      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.toggle();

      // At least: busy start + busy end (+ state change notification).
      expect(notifications, greaterThanOrEqualTo(2));
      expect(controller.busy, isFalse);
    });
  });
}
