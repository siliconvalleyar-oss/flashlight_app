# TODO

Tareas pendientes y mejoras planificadas para futuras versiones.

## v1.1 — PWM / intensidad variable

- [ ] Indagar en tiempo de ejecución si el hardware soporta control de intensidad:
  - Android 15+ (API 35): `CameraCharacteristics.FLASH_INFO_STRENGTH_MAXIMUM_LEVEL` > 1 → usar `CameraManager.setTorchModeStrengthLevel()`.
  - iOS: `AVCaptureDevice.maxAvailableTorchLevel` → slider de intensidad.
- [ ] Exponer la capacidad en `FlashService` (p. ej. `Future<int?> maxStrengthLevel()`).
- [ ] Añadir slider en la UI cuando exista soporte (fallback a ON/OFF).
- [ ] Sincronizar el nivel con el tile si se implementa.

## v1.2 — Sincronización en tiempo real app ↔ tile

- [ ] Reemplazar el modelo basado en `SharedPreferences` por un `MethodChannel`/`EventChannel`
      que emita el estado real del torch (`TorchCallback`) a la app mientras está abierta.
- [ ] Considerar notificación persistente opcional (con acción de toggle) para encender sin abrir la app.

## Iconografía

- [ ] Exportar `assets/logo.svg` a PNG 1024×1024 y generar launcher icons con
      [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) (Android adaptive + iOS).
- [ ] Añadir splash screen acorde al logo.

## Testing

- [ ] Tests del widget con permiso denegado (mockear `PermissionService` que devuelva `false`) y verificar mensaje.
- [ ] Test de `syncFromStore()` ante cambio externo.
- [ ] Integrar mockito o mocktail si la superficie de mocks crece.
- [ ] Cobertura ≥ 80 % en `lib/controllers` y `lib/services`.
- [ ] Prueba manual en dispositivo real sin flash (emuladores no exponen LED).

## Infraestructura

- [ ] CI con GitHub Actions: `flutter analyze`, `flutter test`, `flutter build apk --debug`.
- [ ] Capturas de pantalla reales para este README (`docs/screenshots/`).
- [ ] Publicar release inicial (APK + etiqueta git `v1.0.0`).
- [ ] Definir LICENSE formal (MIT) en la raíz.

## Accesibilidad / UX

- [ ] `Semantics` en el botón (estado ON/OFF anunciado por TalkBack/VoiceOver).
- [ ] Vibración háptica breve al alternar (`HapticFeedback.mediumImpact`).
