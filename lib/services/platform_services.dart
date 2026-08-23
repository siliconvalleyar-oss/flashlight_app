import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'permission_service.dart';
import 'state_store.dart';

/// [StateStore] backed by `shared_preferences`.
///
/// IMPORTANT: on Android `shared_preferences` stores values inside the
/// `FlutterSharedPreferences` XML file and prefixes every key with
/// `flutter.`. The Kotlin `FlashTileService` therefore reads/writes the key
/// `flutter.flash_on` to keep both sides in sync.
class SharedPrefsStateStore implements StateStore {
  static const String _key = 'flash_on';

  @override
  Future<bool> readFlashState() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  @override
  Future<void> writeFlashState(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

/// [PermissionService] backed by `permission_handler`.
///
/// The CAMERA permission must be requested at runtime on Android 6.0+ (the
/// manifest declaration alone is not enough) and it is good practice on iOS
/// as well, even though the torch itself does not require opening a capture
/// session.
class RuntimePermissionService implements PermissionService {
  @override
  Future<bool> ensureCameraPermission() async {
    final status = await Permission.camera.status;
    if (status.isGranted) {
      return true;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      // The OS dialog will not show up again; the user must enable it from
      // the system settings. We surface `false` so the UI can explain it.
      return false;
    }
    final result = await Permission.camera.request();
    return result.isGranted;
  }
}
