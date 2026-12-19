part of '../header_skins.dart';

// ============ Solar Flare (Cosmic Nebula & Aurora Ribbons) ============
// Flowing violet-to-pink plasma ribbons, subtle rotating celestial arc, and
// multi-layered parallax stardust with occasional shooting stars.
const Color _kSolarViolet = Color(0xFF8B5CF6);
const Color _kSolarPink = Color(0xFFEC4899);
const Color _kSolarAmber = Color(0xFFF59E0B);

class _SolarFlareSkin extends StatelessWidget {
  const _SolarFlareSkin(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 14,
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

    // Deep cosmic background
    final bgRect = Offset.zero & size;
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF0B061A), Color(0xFF1A0A2E), Color(0xFF280B2C)]
              : const [Color(0xFFF3EEFF), Color(0xFFFDEEFF), Color(0xFFFFF1E8)],
        ).createShader(bgRect),
    );

    // Drifting nebula bloom orbs
    final orb1 = Offset(w * (0.28 + 0.08 * math.sin(phase)), h * 0.36);
    final orb2 = Offset(w * (0.76 - 0.06 * math.cos(phase)), h * 0.62);
    for (final (center, color, rFactor) in [
      (orb1, _kSolarViolet, 0.56),
      (orb2, _kSolarPink, 0.52),
    ]) {
      final r = math.max(w, h) * rFactor;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: isDark ? 0.30 : 0.18),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }

    // Two undulating luminous plasma ribbons
    for (int b = 0; b < 2; b++) {
      final baseY = h * (b == 0 ? 0.42 : 0.68);
      final amp = h * (b == 0 ? 0.12 : 0.09);
      final path = Path()..moveTo(0, baseY);
      for (double x = 0; x <= w; x += 8) {
        final norm = x / w;
        final wave = math.sin(norm * 2 * math.pi * 1.5 + phase + b * 2.0) * amp +
            math.cos(norm * 2 * math.pi * 2 - phase + b) * (amp * 0.35);
        path.lineTo(x, baseY + wave);
      }
      final ribbonPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = b == 0 ? 18 : 12
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: b == 0
              ? [
                  Colors.transparent,
                  _kSolarViolet.withValues(alpha: isDark ? 0.24 : 0.18),
                  _kSolarPink.withValues(alpha: isDark ? 0.28 : 0.18),
                  Colors.transparent,
                ]
              : [
                  Colors.transparent,
                  _kSolarPink.withValues(alpha: isDark ? 0.18 : 0.14),
                  _kSolarAmber.withValues(alpha: isDark ? 0.18 : 0.12),
                  Colors.transparent,
                ],
        ).createShader(bgRect);
      canvas.drawPath(path, ribbonPaint);
    }

    // Subtle rotating celestial astrolabe ring on upper-right
    final ringCenter = Offset(w * 0.80, h * 0.36);
    final ringR = math.min(w, h) * 0.34;
    canvas.save();
    canvas.translate(ringCenter.dx, ringCenter.dy);
    canvas.rotate(phase);
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = (isDark ? Colors.white : _kSolarViolet)
          .withValues(alpha: isDark ? 0.22 : 0.20);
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

    // Twinkling stardust
    for (int i = 0; i < 14; i++) {
      final sx = w * (((i * 73) % 94 + 3) / 100.0);
      final sy = h * (((i * 41) % 80 + 8) / 100.0);
      final twinkle = 0.2 + 0.8 * (0.5 + 0.5 * math.sin(phase * 2 + i * 1.7));
      final color = i % 3 == 0
          ? _kSolarAmber
          : (i.isEven ? Colors.white : _kSolarPink);
      canvas.drawCircle(
        Offset(sx, sy),
        i % 4 == 0 ? 1.9 : 1.1,
        Paint()..color = color.withValues(alpha: (isDark ? 0.82 : 0.55) * twinkle),
      );
    }

    // Occasional shooting star streak (smoothly fades in/out)
    final streakT = (t * 2) % 1.0;
    if (streakT < 0.45) {
      final p = streakT / 0.45;
      final start = Offset(w * (0.15 + p * 0.55), h * (0.12 + p * 0.36));
      final tail = Offset(start.dx - 42, start.dy - 26);
      final alpha = math.sin(p * math.pi) * (isDark ? 0.75 : 0.45);
      canvas.drawLine(
        tail,
        start,
        Paint()
          ..strokeWidth = 1.6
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
        seconds: 14,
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
    final x = w * (0.5 + 0.45 * math.sin(anim.value * 2 * math.pi));
    final c = Offset(x, h * 0.5);
    canvas.drawCircle(
      c,
      h * 1.5,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _kSolarViolet.withValues(alpha: isDark ? 0.24 : 0.14),
            _kSolarPink.withValues(alpha: isDark ? 0.14 : 0.08),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: h * 1.5)),
    );
  }

  @override
  bool shouldRepaint(covariant _SolarTabPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
