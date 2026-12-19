part of '../header_skins.dart';

// ============ Cyber Grid (Futuristic Neon Perspective Grid) ============
// Smoothly scrolling 3D horizon grid with glowing plasma bar, drifting neon
// orbs, subtle scanlines, and twinkling digital nodes.
const Color _kCyberCyan = Color(0xFF00D4FF);
const Color _kCyberMagenta = Color(0xFFFF2E97);

class _CyberGridSkin extends StatelessWidget {
  const _CyberGridSkin(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 10,
        staticFrame: 0.25,
        painterFor: (anim) => _CyberGridPainter(anim, isDark),
      );
}

class _CyberGridPainter extends CustomPainter {
  _CyberGridPainter(this.anim, this.isDark) : super(repaint: anim);
  final Animation<double> anim;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = anim.value;
    final phase = t * 2 * math.pi;

    // Background gradient
    final bgRect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF050814), Color(0xFF0B1028), Color(0xFF140826)]
            : const [Color(0xFFE8F7FF), Color(0xFFF2EEFF), Color(0xFFFFEEF7)],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // Horizon line position
    final horizonY = h * 0.56;

    // Soft plasma glow at horizon
    final glowCenter = Offset(
      w * (0.5 + 0.14 * math.sin(phase)),
      horizonY,
    );
    final glowRadius = math.max(w, h) * 0.52;
    canvas.drawCircle(
      glowCenter,
      glowRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _kCyberMagenta.withValues(alpha: isDark ? 0.28 : 0.16),
            _kCyberCyan.withValues(alpha: isDark ? 0.14 : 0.08),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius)),
    );

    // Perspective vertical grid lines fanning from horizon center
    final vanish = Offset(w * 0.5, horizonY - h * 0.08);
    final lineColor = isDark
        ? _kCyberCyan.withValues(alpha: 0.28)
        : _kCyberCyan.withValues(alpha: 0.34);
    final vPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.9;
    const cols = 10;
    for (int i = -cols; i <= cols; i++) {
      final bx = w * 0.5 + i * (w * 0.16);
      canvas.drawLine(Offset(vanish.dx, horizonY), Offset(bx, h), vPaint);
    }

    // Scrolling horizontal perspective lines (exponential spacing)
    const rows = 8;
    final scroll = (t * 2) % 1.0; // integer speed = seamless loop
    for (int i = 0; i < rows; i++) {
      final raw = (i + scroll) / rows;
      final eased = raw * raw;
      final y = horizonY + eased * (h - horizonY);
      final alpha = (isDark ? 0.48 : 0.42) * (0.25 + 0.75 * eased);
      canvas.drawLine(
        Offset(0, y),
        Offset(w, y),
        Paint()
          ..color = Color.lerp(_kCyberMagenta, _kCyberCyan, eased)!
              .withValues(alpha: alpha)
          ..strokeWidth = 0.8 + eased * 0.9,
      );
    }

    // Glowing horizon laser line
    final horizonPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          _kCyberCyan.withValues(alpha: isDark ? 0.85 : 0.65),
          _kCyberMagenta.withValues(alpha: isDark ? 0.95 : 0.72),
          _kCyberCyan.withValues(alpha: isDark ? 0.85 : 0.65),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, horizonY - 2, w, 4))
      ..strokeWidth = 1.6;
    canvas.drawLine(Offset(0, horizonY), Offset(w, horizonY), horizonPaint);

    // Floating holographic diamond / hexagon nodes above horizon
    for (int i = 0; i < 6; i++) {
      final seed = i * 1.13;
      final nx = w * (0.12 + 0.155 * i) + math.sin(phase + seed) * 6;
      final ny =
          horizonY * (0.25 + 0.45 * ((i * 37) % 10) / 10) + math.cos(phase + seed) * 5;
      final pulse = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(phase * 2 + seed));
      final color = i.isEven ? _kCyberCyan : _kCyberMagenta;
      final r = 2.0 + (i % 3) * 0.9;
      canvas.drawCircle(
        Offset(nx, ny),
        r * 3.8,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: (isDark ? 0.45 : 0.30) * pulse),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: Offset(nx, ny), radius: r * 3.8)),
      );
      canvas.drawCircle(
        Offset(nx, ny),
        r * 0.7,
        Paint()..color = color.withValues(alpha: (isDark ? 0.95 : 0.75) * pulse),
      );
    }

    // Subtle holographic scanlines
    final scanPaint = Paint()
      ..color = (isDark ? Colors.white : _kCyberCyan)
          .withValues(alpha: isDark ? 0.025 : 0.03)
      ..strokeWidth = 1;
    for (double y = 0; y < h; y += 5) {
      canvas.drawLine(Offset(0, y), Offset(w, y), scanPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CyberGridPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _CyberGridTabDeco extends StatelessWidget {
  const _CyberGridTabDeco(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 10,
        staticFrame: 0.25,
        painterFor: (anim) => _CyberTabPainter(anim, isDark),
      );
}

class _CyberTabPainter extends CustomPainter {
  _CyberTabPainter(this.anim, this.isDark) : super(repaint: anim);
  final Animation<double> anim;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final x = w * ((anim.value) % 1.0);
    final sweep = Offset(x, h * 0.5);
    canvas.drawCircle(
      sweep,
      h * 1.4,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _kCyberCyan.withValues(alpha: isDark ? 0.22 : 0.14),
            _kCyberMagenta.withValues(alpha: isDark ? 0.12 : 0.08),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: sweep, radius: h * 1.4)),
    );
  }

  @override
  bool shouldRepaint(covariant _CyberTabPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
