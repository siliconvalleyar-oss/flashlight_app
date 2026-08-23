import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/flash_controller.dart';
import 'services/flash_service.dart';
import 'services/platform_services.dart';
import 'services/torch_light_service.dart';
import 'ui/screens/home_screen.dart';

void main() {
  runApp(const FlashlightApp());
}

/// Root widget: wires the real implementations (torch_light plugin,
/// shared_preferences, permission_handler) into the [FlashController].
///
/// Dependency injection happens here only; the rest of the app depends on
/// interfaces, which keeps everything unit-testable.
class FlashlightApp extends StatelessWidget {
  /// Creates the root application widget.
  const FlashlightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<FlashController>(
      create: (_) => FlashController(
        flashService: _createFlashService(),
        permissionService: RuntimePermissionService(),
        stateStore: SharedPrefsStateStore(),
      ),
      child: MaterialApp(
        title: 'Flashlight',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColors.background,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.accent,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

// Swapping the torch backend only requires changing this factory.
FlashService _createFlashService() => TorchLightService();
