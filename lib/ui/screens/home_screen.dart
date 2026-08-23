import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/flash_controller.dart';
import '../widgets/flash_toggle_button.dart';

/// Single, minimalist screen: dark background with a big central toggle.
class HomeScreen extends StatefulWidget {
  /// Creates the home screen.
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    // Observe lifecycle events to re-sync state when coming back from the
    // Quick Settings tile (or any other surface that toggled the torch).
    WidgetsBinding.instance.addObserver(this);
    // Fire-and-forget bootstrap; the controller notifies listeners once done.
    Future<void>.microtask(() {
      if (mounted) {
        context.read<FlashController>().loadInitialState();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<FlashController>().syncFromStore();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<FlashController>();
    final isOn = controller.isOn;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: AppColors.background),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              FlashToggleButton(
                isOn: isOn,
                busy: controller.busy,
                onToggle: () => context.read<FlashController>().toggle(),
              ),
              const SizedBox(height: 32),
              Text(
                isOn ? 'ON' : 'OFF',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 6,
                  color: isOn ? AppColors.accent : AppColors.dimText,
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 40,
                child: Text(
                  controller.errorMessage ?? _hint(isOn),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.dimText,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _hint(bool isOn) =>
      isOn ? 'Tap to turn off' : 'Tap the button to light up';
}

/// Color palette used across the app.
abstract final class AppColors {
  /// Near-black background of the app.
  static const Color background = Color(0xFF0B0D12);

  /// Amber used for the "on" state.
  static const Color accent = Color(0xFFFFC94A);

  /// Grey used for the "off" state and secondary text.
  static const Color dim = Color(0xFF3A3F4A);

  /// Dimmed secondary text color.
  static const Color dimText = Color(0xFF8A9099);
}
