# SKILLS

Habilidades y conocimientos técnicos necesarios para mantener y evolucionar este proyecto.

## Flutter / Dart

- **Flutter 3.x**: widgets stateless/stateful, `MaterialApp`, theming oscuro, `AnimatedContainer`/`AnimatedSwitcher`.
- **Dart moderno (3.x)**: null safety, `Future`/`async-await`, clases `abstract final`, records básicos.
- **Effective Dart**: guías de estilo, documentación con `///`, nombres explícitos, evitar estado global.
- **Gestión de estado con `provider`**: `ChangeNotifier`, `context.watch` vs `context.read`, `ChangeNotifierProvider`.

## Arquitectura

- Separación UI / controlador / servicios mediante interfaces (`FlashService`, `StateStore`, `PermissionService`).
- Inyección de dependencias manual en `main.dart` (sin contenedores externos).
- Patrón adaptador: traducir excepciones de plugins a excepciones de dominio.

## Plataforma Android

- **Manifest**: permisos (`CAMERA`, `FLASHLIGHT`), `<uses-feature>` con `required=false`.
- **Quick Settings Tile**: ciclo de vida de `TileService` (`onStartListening`/`onClick`/`onStopListening`), estados del tile (`STATE_ACTIVE`/`STATE_INACTIVE`), permiso `BIND_QUICK_SETTINGS_TILE`.
- **Camera2 API**: `CameraManager.setTorchMode()` (no requiere permiso runtime), `FLASH_INFO_AVAILABLE`, registro de `TorchCallback` para conocer el estado real del hardware.
- **Kotlin interop**: dónde vive el código nativo (`android/app/src/main/kotlin/...`) y cómo lo encuentra el manifest.
- **shared_preferences en nativo**: archivo `FlutterSharedPreferences.xml` y prefijo de claves `flutter.` — clave para la sincronización app ↔ tile.

## Plataforma iOS

- `Info.plist`: claves de privacidad (`NSCameraUsageDescription`) y display name.
- Conceptos de AVFoundation para torch: `AVCaptureDevice.torchMode`, `torchLevel` (base futura para PWM).

## Permisos en tiempo de ejecución

- Modelo de permisos Android 6.0+, estados de `permission_handler` (`granted`, `denied`, `permanentlyDenied`, `restricted`).
- Experiencia de usuario ante denegación permanente (redirigir a ajustes).

## Pruebas

- **Tests unitarios** con fakes/manuales (sin mockito obligatorio): probar `ChangeNotifier` con listeners.
- **Widget tests**: `WidgetTester`, `pumpAndSettle`, envolver la pantalla en un `ChangeNotifierProvider` de prueba.
- Ejecución: `flutter test`, cobertura con `flutter test --coverage`.

## Tooling

- `flutter create`, `flutter pub add/get`, `flutter analyze`, `flutter clean`, `flutter run`, `flutter build apk|ios`.
- Git básico: init, config por repositorio, staging selectivo, commits atómicos.

## Conocimientos complementarios (futuras versiones)

- **PWM/intensidad**: Android 15+ `setTorchModeStrengthLevel` + característica `FLASH_INFO_STRENGTH_MAXIMUM_LEVEL`; iOS `maxAvailableTorchLevel`.
- **MethodChannels personalizados**: para sincronización en tiempo real app ↔ tile (event streams) si se supera el modelo basado en preferencias.
- **CI/CD**: GitHub Actions para `analyze` + `test`; firma de APKs (key.properties fuera del repo).
