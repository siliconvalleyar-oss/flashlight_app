import 'flash_exception.dart';

/// Abstraction over the device torch (rear camera LED).
///
/// Keeping this as an interface allows the UI/controller layer to be tested
/// with fakes and makes it possible to swap the underlying plugin
/// (`torch_light` today, a custom platform channel tomorrow) without touching
/// business logic.
///
/// NOTE ON PWM / INTENSITY CONTROL:
/// This first version only supports binary ON/OFF. If the hardware supports
/// it, variable intensity could be added later:
///  * Android 15+ (API 35) exposes `CameraManager.setTorchModeStrengthLevel`
///    when `FLASH_INFO_STRENGTH_MAXIMUM_LEVEL` is present in camera
///    characteristics.
///  * On iOS, `AVCaptureDevice.torchMode` plus `torchLevel` (0...1, bounded by
///    `maxAvailableTorchLevel`) offers software PWM of the LED.
abstract class FlashService {
  /// Returns `true` when the device has a usable rear flash unit.
  Future<bool> isAvailable();

  /// Turns the torch on.
  ///
  /// Throws a [FlashException] when the flash is missing, busy or fails.
  Future<void> turnOn();

  /// Turns the torch off.
  ///
  /// Throws a [FlashException] when the flash is missing, busy or fails.
  Future<void> turnOff();
}
