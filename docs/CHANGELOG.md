# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y versionado SemVer (`VERSION` en la raíz).

## [v1.0.0] — 2026-08-23

### Added

- Pantalla única minimalista con toggle circular grande: alterna el flash ON/OFF.
- Reflejo claro del estado en la UI (color ámbar/gris, icono, texto y brillo).
- Control del LED mediante el plugin `torch_light` con verificación previa de disponibilidad
  y manejo de excepciones (sin flash, cámara ocupada, error genérico).
- Permiso `CAMERA` solicitado en tiempo de ejecución (`permission_handler`) en Android;
  `NSCameraUsageDescription` declarado en iOS.
- Quick Settings Tile de Android (`FlashTileService`) para encender/apagar desde el panel
  de notificaciones sin abrir la app.
- Sincronización de estado bidireccional app ↔ tile vía `SharedPreferences`
  (`flutter.flash_on`) + `CameraManager.TorchCallback` nativo.
- Arquitectura desacoplada con `provider`: `FlashController` + servicios inyectables
  (`FlashService`, `PermissionService`, `StateStore`).
- Logo maestro vectorial `assets/logo.svg` (cuadrado, escalable) pensado para los launcher icons.
- Tests unitarios del controlador y tests de widget de la pantalla principal.
- Documentación completa en `docs/` (README, API, SKILLS, TODO, CHANGELOG, CONTRIBUTING).
- Archivo `VERSION` (v1.0.0) y `.gitignore` estándar Flutter con exclusiones de secretos.

[Unreleased]: https://github.com/siliconvalleyar-oss/flashlight_app/compare/v1.0.0...HEAD
[v1.0.0]: https://github.com/siliconvalleyar-oss/flashlight_app/releases/tag/v1.0.0
