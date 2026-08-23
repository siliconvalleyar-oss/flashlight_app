import 'package:flashlight_app/services/flash_exception.dart';
import 'package:flashlight_app/services/flash_service.dart';
import 'package:flashlight_app/services/permission_service.dart';
import 'package:flashlight_app/services/state_store.dart';

/// Configurable in-memory [FlashService] used across tests.
class FakeFlashService implements FlashService {
  FakeFlashService({this.available = true, this.failOnTurnOn = false});

  bool available;
  bool failOnTurnOn;
  int turnOnCalls = 0;
  int turnOffCalls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> turnOn() async {
    if (failOnTurnOn) {
      throw const FlashException('hardware failure');
    }
    turnOnCalls++;
  }

  @override
  Future<void> turnOff() async {
    turnOffCalls++;
  }
}

/// In-memory [PermissionService] with a fixed answer.
class FakePermissionService implements PermissionService {
  FakePermissionService(this.granted);

  bool granted;

  @override
  Future<bool> ensureCameraPermission() async => granted;
}

/// In-memory [StateStore].
class InMemoryStateStore implements StateStore {
  bool value = false;

  @override
  Future<bool> readFlashState() async => value;

  @override
  Future<void> writeFlashState(bool newValue) async {
    value = newValue;
  }
}
