# Flashlight App

Aplicación móvil minimalista de linterna construida con **Flutter**, compatible con **Android** e **iOS**. Enciende y apaga el LED del flash de la cámara trasera desde una única pantalla con un botón circular grande, o directamente desde el **Quick Settings Tile** (ajustes rápidos) en Android.

![versión](https://img.shields.io/badge/version-v1.0.0-blue)

## Características

- Un solo toggle central: el estado (ON/OFF) se refleja con color (ámbar/gris), icono y texto.
- Verificación de disponibilidad del flash antes de usarlo, con mensajes de error claros.
- Manejo de permisos en tiempo de ejecución (`CAMERA`).
- **Quick Settings Tile** (Android): controla el LED desde el panel de notificaciones.
- Sincronización bidireccional del estado entre la app y el tile del sistema vía `SharedPreferences` + `TorchCallback`.
- Arquitectura desacoplada: UI → Controller (`provider`) → Servicios (interfaces inyectables).
- Logo maestro vectorial en [`assets/logo.svg`](../assets/logo.svg), usado para generar los launcher icons.

## Estructura del proyecto

```
.
├── lib/
│   ├── main.dart                     # Punto de entrada + inyección de dependencias
│   ├── controllers/
│   │   └── flash_controller.dart     # Lógica de negocio (ChangeNotifier)
│   ├── services/
│   │   ├── flash_service.dart        # Interfaz del torch + notas PWM
│   │   ├── torch_light_service.dart  # Implementación con plugin torch_light
│   │   ├── platform_services.dart    # SharedPreferences + permisos runtime
│   │   ├── state_store.dart          # Interfaz de persistencia de estado
│   │   ├── permission_service.dart   # Interfaz de permisos
│   │   └── flash_exception.dart      # Excepción de dominio
│   └── ui/
│       ├── screens/home_screen.dart  # Pantalla única
│       └── widgets/flash_toggle_button.dart
├── assets/
│   └── logo.svg                      # Logo maestro (launcher icon)
├── android/                          # Manifest + FlashTileService.kt
├── ios/                              # Info.plist (NSCameraUsageDescription)
├── test/                             # Tests unitarios y de widget
├── docs/                             # Esta documentación
└── VERSION                           # v1.0.0
```

## Instalación

Requisitos: Flutter SDK ≥ 3.x, Android SDK / Xcode según plataforma destino.

```bash
flutter clean
flutter pub get
flutter run
```

Para compilar release:

```bash
flutter build apk --release      # Android
flutter build ios --release      # iOS (requiere macOS + Xcode)
```

## Uso

1. Abre la app: verás un botón circular sobre fondo oscuro.
2. Toca el botón para alternar ON/OFF:
   - **ON**: anillo e icono ámbar con brillo, etiqueta `ON`.
   - **OFF**: gris apagado, etiqueta `OFF`.
3. (Solo Android) Desliza el panel de notificaciones, añade el tile **Flashlight** a tus ajustes rápidos y úsalo sin abrir la app.

## Capturas de pantalla

| Apagada | Encendida |
| ------- | --------- |
| _(pendiente: docs/screenshots/off.png)_ | _(pendiente: docs/screenshots/on.png)_ |

> Ver [TODO.md](TODO.md) — tarea de capturas.

## Launcher icon

El archivo `assets/logo.svg` es el diseño maestro cuadrado y escalable. Para generar los iconos nativos:

1. Exportar el SVG a PNG de 1024×1024 (por ejemplo con Inkscape: `inkscape assets/logo.svg -w 1024 -o icon.png`).
2. Usar el paquete [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) apuntando a ese PNG.

Ver [TODO.md](TODO.md) para automatizar este paso.

## Documentación adicional

- [API.md](API.md) — métodos principales, paquetes y referencias cámara/flash.
- [SKILLS.md](SKILLS.md) — habilidades técnicas necesarias para mantener el proyecto.
- [TODO.md](TODO.md) — mejoras futuras (PWM, testing, CI…).
- [CHANGELOG.md](CHANGELOG.md) — historial de cambios por versión.
- [CONTRIBUTING.md](CONTRIBUTING.md) — guía para colaboradores.

## Repositorio

Proyecto público: `https://github.com/siliconvalleyar-oss/flashlight_app`

## Licencia

MIT — ver cabecera de cada archivo al publicar.
