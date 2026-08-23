import 'package:torch_light/torch_light.dart';

import 'flash_exception.dart';
import 'flash_service.dart';

/// [FlashService] backed by the `torch_light` plugin.
///
/// The plugin talks to `android.hardware.camera2` (API 21+) on Android and
/// `AVFoundation` on iOS. All plugin-specific exceptions are translated into
/// the domain [FlashException] so upper layers stay decoupled.
class TorchLightService implements FlashService {
  @override
  Future<bool> isAvailable() async {
    try {
      return await TorchLight.isTorchAvailable();
    } on Exception {
      // Any failure here is treated as "no torch": safer than crashing.
      return false;
    }
  }

  @override
  Future<void> turnOn() async {
    try {
      // PWM note: a future implementation could pass an intensity argument
      // here if the platform channel is extended (see [FlashService] docs).
      await TorchLight.enableTorch();
    } on EnableTorchNotAvailableException {
      throw const FlashException('This device has no flashlight.');
    } on EnableTorchExistentUserException {
      throw const FlashException(
        'The camera is being used by another app. Close it and try again.',
      );
    } on Exception catch (e) {
      throw FlashException('Could not turn on the flashlight: $e');
    }
  }

  @override
  Future<void> turnOff() async {
    try {
      await TorchLight.disableTorch();
    } on DisableTorchNotAvailableException {
      throw const FlashException('This device has no flashlight.');
    } on DisableTorchExistentUserException {
      throw const FlashException(
        'The camera is being used by another app. Close it and try again.',
      );
    } on Exception catch (e) {
      throw FlashException('Could not turn off the flashlight: $e');
    }
  }
}
