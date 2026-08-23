/// Abstraction over runtime permission handling, kept as an interface so the
/// controller can be unit tested without a real OS permission flow.
abstract class PermissionService {
  /// Requests the CAMERA permission if needed.
  ///
  /// Returns `true` when the permission is granted (or was already granted).
  Future<bool> ensureCameraPermission();
}
