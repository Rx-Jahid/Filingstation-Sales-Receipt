import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_colors.dart';

class DottedWaveBackground extends StatelessWidget {
  final Widget child;

  const DottedWaveBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: AppColors.background),
        ),
        const Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _DottedWavePainter(),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _DottedWavePainter extends CustomPainter {
  const _DottedWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final waveConfigs = <({
      double yFactor,
      double amplitude,
      double frequency,
      double phase,
      double dotSpacing,
      double dotRadius,
      Color color,
    })>[
      (
        yFactor: 0.06,
        amplitude: 16,
        frequency: 2.2,
        phase: 0.0,
        dotSpacing: 9.5,
        dotRadius: 1.9,
        color: AppColors.primaryLight.withValues(alpha: 0.17),
      ),
      (
        yFactor: 0.11,
        amplitude: 14,
        frequency: 2.2,
        phase: 0.5,
        dotSpacing: 9.0,
        dotRadius: 1.6,
        color: AppColors.primaryAccent.withValues(alpha: 0.19),
      ),
      (
        yFactor: 0.17,
        amplitude: 18,
        frequency: 1.9,
        phase: 1.1,
        dotSpacing: 10.0,
        dotRadius: 2.0,
        color: AppColors.primary.withValues(alpha: 0.14),
      ),
      (
        yFactor: 0.23,
        amplitude: 15,
        frequency: 1.9,
        phase: 1.7,
        dotSpacing: 9.0,
        dotRadius: 1.7,
        color: AppColors.goldAccent.withValues(alpha: 0.22),
      ),
      (
        yFactor: 0.30,
        amplitude: 20,
        frequency: 2.1,
        phase: 2.3,
        dotSpacing: 9.5,
        dotRadius: 1.9,
        color: AppColors.primaryLight.withValues(alpha: 0.17),
      ),
      (
        yFactor: 0.36,
        amplitude: 14,
        frequency: 2.1,
        phase: 2.9,
        dotSpacing: 9.0,
        dotRadius: 1.6,
        color: AppColors.primaryDark.withValues(alpha: 0.12),
      ),
      (
        yFactor: 0.43,
        amplitude: 19,
        frequency: 1.8,
        phase: 0.4,
        dotSpacing: 9.5,
        dotRadius: 2.0,
        color: AppColors.primaryAccent.withValues(alpha: 0.19),
      ),
      (
        yFactor: 0.49,
        amplitude: 15,
        frequency: 1.8,
        phase: 1.0,
        dotSpacing: 9.0,
        dotRadius: 1.7,
        color: AppColors.primary.withValues(alpha: 0.14),
      ),
      (
        yFactor: 0.56,
        amplitude: 22,
        frequency: 2.3,
        phase: 1.6,
        dotSpacing: 9.5,
        dotRadius: 2.0,
        color: AppColors.primaryLight.withValues(alpha: 0.18),
      ),
      (
        yFactor: 0.62,
        amplitude: 16,
        frequency: 2.3,
        phase: 2.2,
        dotSpacing: 9.0,
        dotRadius: 1.6,
        color: AppColors.goldAccent.withValues(alpha: 0.22),
      ),
      (
        yFactor: 0.69,
        amplitude: 20,
        frequency: 1.9,
        phase: 2.8,
        dotSpacing: 9.5,
        dotRadius: 1.9,
        color: AppColors.primary.withValues(alpha: 0.14),
      ),
      (
        yFactor: 0.75,
        amplitude: 15,
        frequency: 1.9,
        phase: 0.3,
        dotSpacing: 9.0,
        dotRadius: 1.7,
        color: AppColors.primaryAccent.withValues(alpha: 0.19),
      ),
      (
        yFactor: 0.82,
        amplitude: 18,
        frequency: 2.0,
        phase: 1.2,
        dotSpacing: 9.5,
        dotRadius: 1.9,
        color: AppColors.primaryLight.withValues(alpha: 0.17),
      ),
      (
        yFactor: 0.88,
        amplitude: 14,
        frequency: 2.0,
        phase: 1.9,
        dotSpacing: 9.0,
        dotRadius: 1.6,
        color: AppColors.primaryDark.withValues(alpha: 0.12),
      ),
      (
        yFactor: 0.94,
        amplitude: 16,
        frequency: 2.2,
        phase: 2.5,
        dotSpacing: 9.5,
        dotRadius: 1.9,
        color: AppColors.goldAccent.withValues(alpha: 0.21),
      ),
      (
        yFactor: 0.98,
        amplitude: 12,
        frequency: 2.2,
        phase: 3.1,
        dotSpacing: 9.0,
        dotRadius: 1.6,
        color: AppColors.primaryLight.withValues(alpha: 0.16),
      ),
    ];

    final paint = Paint()..style = PaintingStyle.fill;

    for (final wave in waveConfigs) {
      paint.color = wave.color;
      final baseY = size.height * wave.yFactor;
      for (double x = 0; x <= size.width; x += wave.dotSpacing) {
        final t = (x / size.width) * math.pi * 2 * wave.frequency + wave.phase;
        final y = baseY + math.sin(t) * wave.amplitude;
        canvas.drawCircle(Offset(x, y), wave.dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
