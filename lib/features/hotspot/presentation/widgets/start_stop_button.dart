import 'package:flutter/material.dart';

class StartStopButton extends StatelessWidget {
  final bool isRunning;
  final bool isLoading;
  final VoidCallback onPressed;

  const StartStopButton({
    super.key,
    required this.isRunning,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final buttonColor = isRunning ? Colors.red : Colors.green;

    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: isRunning ? 180 : 160,
        height: isRunning ? 180 : 160,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isLoading
              ? colorScheme.surfaceContainerHighest
              : buttonColor.withAlpha(25),
          border: Border.all(
            color: isLoading ? colorScheme.outline : buttonColor,
            width: 3,
          ),
          boxShadow: isRunning && !isLoading
              ? [
                  BoxShadow(
                    color: Colors.green.withAlpha(76),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ]
              : [],
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: colorScheme.primary,
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded,
                      size: 56,
                      color: buttonColor,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isRunning ? 'STOP' : 'START',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: buttonColor,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
