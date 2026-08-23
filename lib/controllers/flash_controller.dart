import 'package:flutter/foundation.dart';

import '../services/flash_exception.dart';
import '../services/flash_service.dart';
import '../services/permission_service.dart';
import '../services/state_store.dart';

/// Business logic for the flashlight screen.
///
/// Responsibilities:
///  * Toggle the torch through [FlashService] (async, never blocking UI).
///  * Request the CAMERA runtime permission before the first turn-on.
///  * Persist every state change via [StateStore] so the Android Quick
///    Settings tile can read it, and re-read it on startup/resume so the app
///    reflects changes made from the tile.
///
/// The UI only listens to this [ChangeNotifier]; it never talks to plugins.
class FlashController extends ChangeNotifier {
  /// Creates a controller with its collaborators injected.
  FlashController({
    required FlashService flashService,
    required PermissionService permissionService,
    required StateStore stateStore,
  }) : _flash = flashService,
       _permissions = permissionService,
       _store = stateStore;

  final FlashService _flash;
  final PermissionService _permissions;
  final StateStore _store;

  bool _isOn = false;
  bool _busy = false;
  bool _torchAvailable = true;
  String? _errorMessage;

  /// Whether the torch is currently considered ON by this app.
  bool get isOn => _isOn;

  /// Whether a toggle operation is in flight (used to disable the button).
  bool get busy => _busy;

  /// Whether the device exposes a usable flash unit.
  bool get torchAvailable => _torchAvailable;

  /// Last user-facing error, or `null` when everything is fine.
  String? get errorMessage => _errorMessage;

  /// Loads the persisted state at start-up so the UI matches whatever the
  /// Quick Settings tile did last.
  Future<void> loadInitialState() async {
    _isOn = await _store.readFlashState();
    _torchAvailable = await _flash.isAvailable();
    notifyListeners();
  }

  /// Re-reads the persisted state; called when the app returns to foreground
  /// to pick up changes made from the Quick Settings tile while backgrounded.
  Future<void> syncFromStore() async {
    final stored = await _store.readFlashState();
    if (stored != _isOn) {
      _isOn = stored;
      notifyListeners();
    }
  }

  /// Flips the torch. Safe to call repeatedly; concurrent taps are ignored
  /// while one operation is still running.
  Future<void> toggle() async {
    if (_busy) {
      return;
    }
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Availability check happens BEFORE attempting any hardware call.
      if (!await _flash.isAvailable()) {
        _torchAvailable = false;
        _errorMessage =
            'No flashlight found on this device. '
            'The flash LED is not available.';
        return;
      }

      if (_isOn) {
        await _flash.turnOff();
        _isOn = false;
      } else {
        // Runtime permission gate: required on Android 6.0+, good practice
        // on iOS (NSCameraUsageDescription is declared in Info.plist).
        if (!await _permissions.ensureCameraPermission()) {
          _errorMessage =
              'Camera permission is needed to control the flash. '
              'Enable it in system settings.';
          return;
        }
        await _flash.turnOn();
        _isOn = true;
      }

      // Persist AFTER a successful hardware call so the QS tile stays in sync
      // even if the OS kills the process right after.
      await _store.writeFlashState(_isOn);
    } on FlashException catch (e) {
      _errorMessage = e.message;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
