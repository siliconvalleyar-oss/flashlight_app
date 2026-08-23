/// Simple key/value persistence for the torch state.
///
/// The Quick Settings tile service (`FlashTileService`) reads and writes the
/// exact same key on the Android side, which is what keeps the in-app UI and
/// the system tile synchronized.
abstract class StateStore {
  /// Reads the persisted torch state. Defaults to `false` (off).
  Future<bool> readFlashState();

  /// Persists the new torch state so other surfaces (QS tile) can see it.
  Future<void> writeFlashState(bool value);
}
