import 'dart:async';
import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Lightweight translucent dark-glass container used across BumbleBee panels
/// and cards without heavy `BackdropFilter` passes.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 20,
    this.borderColor,
    this.glowColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? borderColor;
  final Color? glowColor;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: BumbleBeeTheme.glassSurface,
        border: Border.all(
          color: borderColor ?? BumbleBeeTheme.borderSubtle,
        ),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xE0141D2E),
            Color(0xD40B101B),
          ],
        ),
        boxShadow: [
          const BoxShadow(
            color: Color(0x66000000),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
          if (glowColor != null)
            BoxShadow(
              color: glowColor!.withValues(alpha: 0.14),
              blurRadius: 26,
              spreadRadius: -6,
            ),
        ],
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Animated obsidian starfield and ambient nebula glow backdrop isolated in
/// [RepaintBoundary] layers with a gentle throttled animation tick.
class StarfieldBackground extends StatefulWidget {
  const StarfieldBackground({super.key, required this.child});

  final Widget child;

  @override
  State<StarfieldBackground> createState() => _StarfieldBackgroundState();
}

class _StarfieldBackgroundState extends State<StarfieldBackground> {
  final ValueNotifier<double> _phase = ValueNotifier<double>(0);
  Timer? _tickTimer;

  @override
  void initState() {
    super.initState();
    // Gentle ~8 FPS ambient twinkle/drift keeps Flutter Web silky and responsive.
    _tickTimer = Timer.periodic(const Duration(milliseconds: 120), (_) {
      final next = _phase.value + 0.004;
      _phase.value = next >= 1.0 ? next - 1.0 : next;
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _NebulaBackdropPainter(),
            ),
          ),
        ),
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _StarfieldPainter(phase: _phase),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _NebulaBackdropPainter extends CustomPainter {
  const _NebulaBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = BumbleBeeTheme.obsidian,
    );

    final amberGlow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              BumbleBeeTheme.amber.withValues(alpha: 0.14),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.5, size.height * 0.36),
              radius: math.max(size.width, size.height) * 0.48,
            ),
          );
    canvas.drawRect(Offset.zero & size, amberGlow);

    final cyanGlow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              BumbleBeeTheme.cyan.withValues(alpha: 0.08),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.18, size.height * 0.78),
              radius: math.max(size.width, size.height) * 0.4,
            ),
          );
    canvas.drawRect(Offset.zero & size, cyanGlow);
  }

  @override
  bool shouldRepaint(_NebulaBackdropPainter oldDelegate) => false;
}

class _StarfieldPainter extends CustomPainter {
  _StarfieldPainter({required this.phase}) : super(repaint: phase);

  final ValueNotifier<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = phase.value;
    final starPaint = Paint()..style = PaintingStyle.fill;
    const starCount = 48;
    for (var i = 0; i < starCount; i++) {
      final seedA = (i * 73 + 19) % 1000 / 1000.0;
      final seedB = (i * 137 + 41) % 1000 / 1000.0;
      final drift = math.sin((progress + seedA) * math.pi * 2) * 6;
      final x = seedA * size.width;
      final y = (seedB * size.height + drift) % size.height;
      final twinkle =
          0.24 +
          0.48 *
              (0.5 + 0.5 * math.sin((progress * 2 + seedB * 5) * math.pi * 2));
      final radius = i % 7 == 0 ? 1.7 : 1.0;
      starPaint.color =
          (i % 9 == 0 ? BumbleBeeTheme.amberBright : BumbleBeeTheme.textPrimary)
              .withValues(alpha: twinkle);
      canvas.drawCircle(Offset(x, y), radius, starPaint);
    }
  }

  @override
  bool shouldRepaint(_StarfieldPainter oldDelegate) => false;
}
