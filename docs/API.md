# API

Referencia de los métodos principales, paquetes utilizados y detalles de la integración con la cámara/flash.

## Arquitectura (resumen)

```
UI (HomeScreen / FlashToggleButton)
        │  provider (context.read / watch)
        ▼
FlashController (ChangeNotifier)
        │
        ├── FlashService ──────► TorchLightService ──► plugin torch_light
        ├── PermissionService ► RuntimePermissionService ► permission_handler
        └── StateStore ───────► SharedPrefsStateStore ► shared_preferences
                                                          │
                              FlashTileService.kt ◄──────┘
                              (misma preferencia: flutter.flash_on)
```

## `lib/services/flash_service.dart`

### `abstract class FlashService`

| Método | Retorno | Descripción |
| ------ | ------- | ----------- |
| `isAvailable()` | `Future<bool>` | Indica si el dispositivo tiene flash utilizable. Debe consultarse **antes** de encender. |
| `turnOn()` | `Future<void>` | Enciende el LED. Lanza `FlashException` si falla. |
| `turnOff()` | `Future<void>` | Apaga el LED. Lanza `FlashException` si falla. |

> **PWM:** la interfaz documenta cómo extender a intensidad variable en el futuro (`CameraManager.setTorchModeStrengthLevel` en Android 15+, `AVCaptureDevice.torchLevel` en iOS).

### `class FlashException`
Excepción de dominio con `message` legible por el usuario.

## `lib/services/torch_light_service.dart`

`TorchLightService implements FlashService` — adapta el plugin [`torch_light`](https://pub.dev/packages/torch_light):

| torch_light | Mapeo |
| ----------- | ----- |
| `TorchLight.isTorchAvailable()` | `isAvailable()` (cualquier error → `false`) |
| `TorchLight.enableTorch()` | `turnOn()`; traduce `EnableTorchNotAvailableException`, `EnableTorchExistentUserException` y `EnableTorchException` |
| `TorchLight.disableTorch()` | `turnOff()`; traduce las excepciones `Disable*` equivalentes |

### Canal nativo del plugin
- Nombre del canal: `com.svprdga.torchlight/main`.
- Android: usa `android.hardware.camera2` (`setTorchMode`) — no requiere abrir sesión de captura.
- iOS: usa `AVCaptureDevice.torchMode`.

## `lib/services/platform_services.dart`

### `class RuntimePermissionService implements PermissionService`
- `ensureCameraPermission() → Future<bool>`: consulta `Permission.camera.status`; si no está concedida solicita con `Permission.camera.request()`. Devuelve `false` también cuando el permiso está denegado permanentemente (la UI muestra instrucciones para activarlo desde ajustes).

### `class SharedPrefsStateStore implements StateStore`
- `readFlashState() → Future<bool>`: lee `flash_on` (`SharedPreferences.getBool`, defecto `false`).
- `writeFlashState(bool) → Future<void>`: escribe el nuevo estado.

**Sincronización con el tile:** en Android, `shared_preferences` persiste en el archivo `FlutterSharedPreferences.xml` anteponiendo el prefijo `flutter.` a cada clave. El `TileService` nativo (`android/app/src/main/kotlin/.../FlashTileService.kt`) lee/escribe exactamente `flutter.flash_on`, y mientras está escuchando registra un `CameraManager.TorchCallback` que corrige la preferencia y el tile ante cualquier cambio de hardware (incluidos cambios externos). La app re-sincroniza en `loadInitialState()` y al volver a primer plano (`syncFromStore()`).

## `lib/controllers/flash_controller.dart`

### `class FlashController extends ChangeNotifier`

| Miembro | Tipo | Descripción |
| ------- | ---- | ----------- |
| `isOn` | `bool` | Estado actual del torch según la app. |
| `busy` | `bool` | `true` mientras hay una operación en curso (deshabilita taps simultáneos). |
| `torchAvailable` | `bool` | Resultado de la última verificación de hardware. |
| `errorMessage` | `String?` | Último error orientado al usuario o `null`. |
| `loadInitialState()` | `Future<void>` | Lee estado persistido + disponibilidad al arrancar. |
| `syncFromStore()` | `Future<void>` | Relee la preferencia al volver a primer plano (sincroniza con el tile). |
| `toggle()` | `Future<void>` | Verifica disponibilidad → permiso → enciende/apaga → persiste. Maneja todas las excepciones internamente. |

## `android/.../FlashTileService.kt` (Android)

Servicio `TileService` declarado en el manifest con permiso `BIND_QUICK_SETTINGS_TILE`:

| Método | Comportamiento |
| ------ | -------------- |
| `onStartListening()` | Registra `TorchCallback` y pinta el tile con el estado persistido. El callback entrega inmediatamente el estado real del hardware. |
| `onClick()` | Alterna con `CameraManager.setTorchMode` sobre la primera cámara con `FLASH_INFO_AVAILABLE == true`; persiste y actualiza el tile. No requiere permiso CAMERA runtime. |
| `onStopListening()` | Desregistra el callback. |

## Permisos de plataforma

| Plataforma | Permiso | Dónde |
| ---------- | ------- | ----- |
| Android | `CAMERA` (runtime), `FLASHLIGHT` (legacy), feature `android.hardware.camera.flash` (no requerida) | `android/app/src/main/AndroidManifest.xml` |
| iOS | `NSCameraUsageDescription` | `ios/Runner/Info.plist` |

## Paquetes usados

| Paquete | Uso |
| ------- | --- |
| [`provider`](https://pub.dev/packages/provider) | Inyección de dependencias + estado reactivo. |
| [`torch_light`](https://pub.dev/packages/torch_light) | Control del flash (Android/iOS). |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Persistencia del estado compartida con el tile. |
| [`permission_handler`](https://pub.dev/packages/permission_handler) | Permiso `CAMERA` en tiempo de ejecución. |

> Nota: el requisito original mencionaba el paquete `flashlight`; dicho paquete está abandonado (sin null safety desde Dart 2.12) y fue sustituido por `torch_light`, mantenido y con API equivalente.
