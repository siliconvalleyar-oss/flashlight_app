import 'package:flutter/material.dart';

import '../screens/home_screen.dart';

/// Big circular toggle that represents the torch state.
///
/// Visual feedback rules (requirement: state must be clearly reflected):
///  * ON  -> amber glow ring + filled amber lightbulb.
///  * OFF -> grey outline + grey lightbulb.
class FlashToggleButton extends StatelessWidget {
  /// Creates the toggle button.
  const FlashToggleButton({
    required this.isOn,
    required this.busy,
    required this.onToggle,
    super.key,
  });

  /// Current torch state.
  final bool isOn;

  /// Whether an async operation is running (disables further taps).
  final bool busy;

  /// Invoked when the user taps the button.
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final accent = isOn ? AppColors.accent : AppColors.dim;

    return GestureDetector(
      onTap: busy ? null : onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isOn
              ? AppColors.accent.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.04),
          border: Border.all(color: accent, width: isOn ? 3 : 2),
          boxShadow: [
            // Glow only while ON, giving instant visual feedback.
            if (isOn)
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.45),
                blurRadius: 60,
                spreadRadius: 8,
              ),
          ],
        ),
        child: Center(
          child: busy
              ? const SizedBox(
                  width: 64,
                  height: 64,
                  child: CircularProgressIndicator(
                    color: AppColors.accent,
                    strokeWidth: 3,
                  ),
                )
              : AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    isOn ? Icons.lightbulb : Icons.lightbulb_outlined,
                    key: ValueKey<bool>(isOn),
                    size: 88,
                    color: isOn ? AppColors.accent : AppColors.dimText,
                  ),
                ),
        ),
      ),
    );
  }
}
