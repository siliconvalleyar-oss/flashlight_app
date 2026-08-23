# Contributing

¡Gracias por tu interés en contribuir a **Flashlight App**!

## Cómo contribuir

1. Haz fork del repositorio y crea una rama descriptiva:
   ```bash
   git checkout -b feature/mi-mejora
   ```
2. Realiza tus cambios siguiendo las convenciones del proyecto (abajo).
3. Verifica que todo pasa antes de proponer el PR:
   ```bash
   flutter analyze
   flutter test
   ```
4. Commit con mensaje claro y descriptivo (español o inglés, imperativo):
   ```bash
   git commit -m "Add intensity slider when hardware supports PWM"
   ```
5. Push y abre un Pull Request contra `main`, describiendo qué resuelve.

## Convenciones del proyecto

### Estilo de código

- Guía de estilo **Effective Dart** (el linter ya la aplica vía `analysis_options.yaml`).
- Comentarios `///` de documentación en APIs públicas; comentarios explicativos solo en secciones críticas.
- Asíncronía con `async/await`; nunca bloquear la UI.
- Lógica de negocio únicamente en `lib/controllers/` y `lib/services/`; la UI no habla con plugins directamente.
- Toda funcionalidad nueva debe ser testeable: depende de interfaces, no de implementaciones.

### Estructura

```
lib/services/    → abstracciones + implementaciones de plataforma (plugins)
lib/controllers/ → ChangeNotifiers con la lógica de negocio
lib/ui/          → pantallas y widgets puros
test/            → tests unitarios y de widget
docs/            → documentación Markdown (actualízala si cambias la API)
```

### Versionado

- Al fusionar cambios relevantes, actualiza `pubspec.yaml`, el archivo `VERSION` y `docs/CHANGELOG.md`.
- Seguimos SemVer: MAJOR.MINOR.PATCH.

### Commits

- Un commit = un cambio lógico coherente.
- No commitear nunca: claves, keystores, `.env`, binarios de build (`.gitignore` ya lo cubre; revísalo si añades rutas nuevas).

## Reportar bugs

Abre un issue con:

- Dispositivo y versión de Android/iOS.
- Pasos para reproducir.
- Salida de `flutter doctor -v` si es relevante.

## Dudas

Abre un issue con la etiqueta `question` o contacta a [@siliconvalleyar-oss](https://github.com/siliconvalleyar-oss).
