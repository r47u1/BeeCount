part of '../header_skins.dart';

// ============ Cyber Grid (Smooth Neon Perspective Grid) ============
// Optimized for 60/120Hz: no opaque full-screen bg fill, no scanline moire
// flicker, and zero per-particle shader allocations inside draw loops.
const Color _kCyberCyan = Color(0xFF00D4FF);
const Color _kCyberMagenta = Color(0xFFFF2E97);

class _CyberGridSkin extends StatelessWidget {
  const _CyberGridSkin(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 14,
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

    // Gentle plasma ambient glow near horizon (single shader)
    final horizonY = h * 0.62;
    final glowCenter = Offset(
      w * (0.5 + 0.12 * math.sin(phase)),
      horizonY,
    );
    final glowRadius = math.max(w, h) * 0.50;
    canvas.drawCircle(
      glowCenter,
      glowRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _kCyberMagenta.withValues(alpha: isDark ? 0.18 : 0.11),
            _kCyberCyan.withValues(alpha: isDark ? 0.10 : 0.06),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius)),
    );

    // Subtle perspective vertical lines below horizon
    final vPaint = Paint()
      ..color = _kCyberCyan.withValues(alpha: isDark ? 0.14 : 0.16)
      ..strokeWidth = 0.8;
    const cols = 8;
    for (int i = -cols; i <= cols; i++) {
      final bx = w * 0.5 + i * (w * 0.18);
      canvas.drawLine(Offset(w * 0.5, horizonY), Offset(bx, h), vPaint);
    }

    // Smooth scrolling horizontal perspective lines
    const rows = 7;
    final scroll = (t * 2) % 1.0;
    for (int i = 0; i < rows; i++) {
      final raw = (i + scroll) / rows;
      final eased = raw * raw;
      final y = horizonY + eased * (h - horizonY);
      final alpha = (isDark ? 0.24 : 0.20) * (0.2 + 0.8 * eased);
      canvas.drawLine(
        Offset(0, y),
        Offset(w, y),
        Paint()
          ..color = Color.lerp(_kCyberMagenta, _kCyberCyan, eased)!
              .withValues(alpha: alpha)
          ..strokeWidth = 0.7 + eased * 0.6,
      );
    }

    // Soft horizon laser line (single gradient)
    final horizonPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          _kCyberCyan.withValues(alpha: isDark ? 0.45 : 0.35),
          _kCyberMagenta.withValues(alpha: isDark ? 0.52 : 0.38),
          _kCyberCyan.withValues(alpha: isDark ? 0.45 : 0.35),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, horizonY - 1, w, 2))
      ..strokeWidth = 1.3;
    canvas.drawLine(Offset(0, horizonY), Offset(w, horizonY), horizonPaint);

    // Floating holographic nodes (concentric circles = zero shader churn)
    for (int i = 0; i < 6; i++) {
      final seed = i * 1.13;
      final nx = w * (0.12 + 0.155 * i) + math.sin(phase + seed) * 5;
      final ny =
          horizonY * (0.22 + 0.50 * ((i * 37) % 10) / 10) + math.cos(phase + seed) * 4;
      final pulse = 0.55 + 0.45 * math.sin(phase + seed);
      final color = i.isEven ? _kCyberCyan : _kCyberMagenta;
      final r = 2.0 + (i % 3) * 0.7;
      canvas.drawCircle(
        Offset(nx, ny),
        r * 3.0,
        Paint()..color = color.withValues(alpha: (isDark ? 0.14 : 0.10) * pulse),
      );
      canvas.drawCircle(
        Offset(nx, ny),
        r * 0.85,
        Paint()..color = color.withValues(alpha: (isDark ? 0.72 : 0.55) * pulse),
      );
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
        seconds: 14,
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
    final x = w * (0.5 + 0.40 * math.sin(anim.value * 2 * math.pi));
    final sweep = Offset(x, h * 0.5);
    canvas.drawCircle(
      sweep,
      h * 1.4,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _kCyberCyan.withValues(alpha: isDark ? 0.18 : 0.12),
            _kCyberMagenta.withValues(alpha: isDark ? 0.10 : 0.06),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: sweep, radius: h * 1.4)),
    );
  }

  @override
  bool shouldRepaint(covariant _CyberTabPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
