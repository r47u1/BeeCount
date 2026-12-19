part of '../header_skins.dart';

// ============ Solar Flare (Smooth Cosmic Nebula & Ribbons) ============
// Optimized for 60/120Hz: no opaque bg fill, smooth single-frequency waves,
// soft stardust without rapid twinkling flicker.
const Color _kSolarViolet = Color(0xFF8B5CF6);
const Color _kSolarPink = Color(0xFFEC4899);
const Color _kSolarAmber = Color(0xFFF59E0B);

class _SolarFlareSkin extends StatelessWidget {
  const _SolarFlareSkin(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 16,
        staticFrame: 0.42,
        painterFor: (anim) => _SolarFlarePainter(anim, isDark),
      );
}

class _SolarFlarePainter extends CustomPainter {
  _SolarFlarePainter(this.anim, this.isDark) : super(repaint: anim);
  final Animation<double> anim;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = anim.value;
    final phase = t * 2 * math.pi;
    final bgRect = Offset.zero & size;

    // Two soft drifting nebula orbs
    final orb1 = Offset(w * (0.28 + 0.06 * math.sin(phase)), h * 0.22);
    final orb2 = Offset(w * (0.76 - 0.05 * math.cos(phase)), h * 0.45);
    for (final (center, color, rFactor) in [
      (orb1, _kSolarViolet, 0.50),
      (orb2, _kSolarPink, 0.46),
    ]) {
      final r = math.max(w, h) * rFactor;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: isDark ? 0.19 : 0.12),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }

    // Two smooth plasma ribbons
    for (int b = 0; b < 2; b++) {
      final baseY = h * (b == 0 ? 0.28 : 0.58);
      final amp = h * (b == 0 ? 0.06 : 0.05);
      final path = Path()..moveTo(0, baseY);
      for (double x = 0; x <= w; x += 12) {
        final norm = x / w;
        final wave = math.sin(norm * 2 * math.pi + phase + b * 2.0) * amp;
        path.lineTo(x, baseY + wave);
      }
      final ribbonPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = b == 0 ? 20 : 14
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: b == 0
              ? [
                  Colors.transparent,
                  _kSolarViolet.withValues(alpha: isDark ? 0.15 : 0.11),
                  _kSolarPink.withValues(alpha: isDark ? 0.18 : 0.12),
                  Colors.transparent,
                ]
              : [
                  Colors.transparent,
                  _kSolarPink.withValues(alpha: isDark ? 0.12 : 0.09),
                  _kSolarAmber.withValues(alpha: isDark ? 0.12 : 0.08),
                  Colors.transparent,
                ],
        ).createShader(bgRect);
      canvas.drawPath(path, ribbonPaint);
    }

    // Subtle rotating celestial astrolabe ring on upper-right
    final ringCenter = Offset(w * 0.80, h * 0.18);
    final ringR = math.min(w, h) * 0.22;
    canvas.save();
    canvas.translate(ringCenter.dx, ringCenter.dy);
    canvas.rotate(phase);
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = (isDark ? Colors.white : _kSolarViolet)
          .withValues(alpha: isDark ? 0.16 : 0.14);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: ringR),
      0.2,
      math.pi * 0.85,
      false,
      arcPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: ringR * 0.72),
      math.pi * 0.9,
      math.pi * 0.65,
      false,
      arcPaint,
    );
    canvas.restore();

    // Gentle glowing stardust (slow breathing, no harsh flicker)
    for (int i = 0; i < 12; i++) {
      final sx = w * (((i * 73) % 92 + 4) / 100.0);
      final sy = h * (((i * 41) % 78 + 8) / 100.0);
      final twinkle = 0.5 + 0.5 * (0.5 + 0.5 * math.sin(phase + i * 1.7));
      final color = i % 3 == 0
          ? _kSolarAmber
          : (i.isEven ? Colors.white : _kSolarPink);
      canvas.drawCircle(
        Offset(sx, sy),
        i % 4 == 0 ? 1.8 : 1.2,
        Paint()..color = color.withValues(alpha: (isDark ? 0.55 : 0.36) * twinkle),
      );
    }

    // Smooth shooting star streak
    if (t < 0.35) {
      final p = t / 0.35;
      final start = Offset(w * (0.14 + p * 0.55), h * (0.08 + p * 0.22));
      final tail = Offset(start.dx - 44, start.dy - 24);
      final alpha = math.sin(p * math.pi) * (isDark ? 0.55 : 0.35);
      canvas.drawLine(
        tail,
        start,
        Paint()
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: [
              Colors.transparent,
              _kSolarAmber.withValues(alpha: alpha),
              Colors.white.withValues(alpha: alpha),
            ],
          ).createShader(Rect.fromPoints(tail, start)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SolarFlarePainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _SolarFlareTabDeco extends StatelessWidget {
  const _SolarFlareTabDeco(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 16,
        staticFrame: 0.42,
        painterFor: (anim) => _SolarTabPainter(anim, isDark),
      );
}

class _SolarTabPainter extends CustomPainter {
  _SolarTabPainter(this.anim, this.isDark) : super(repaint: anim);
  final Animation<double> anim;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final x = w * (0.5 + 0.42 * math.sin(anim.value * 2 * math.pi));
    final c = Offset(x, h * 0.5);
    canvas.drawCircle(
      c,
      h * 1.4,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _kSolarViolet.withValues(alpha: isDark ? 0.20 : 0.12),
            _kSolarPink.withValues(alpha: isDark ? 0.12 : 0.07),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: h * 1.4)),
    );
  }

  @override
  bool shouldRepaint(covariant _SolarTabPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
