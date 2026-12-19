part of '../header_skins.dart';

// ============ Quantum Pulse (Smooth Holographic Atom & Rings) ============
// Optimized for 60/120Hz: no opaque bg fill, gentle stroke alpha, and zero
// per-particle shader allocations inside draw loops.
const Color _kQuantumEmerald = Color(0xFF00E676);
const Color _kQuantumTeal = Color(0xFF00BFA5);

class _QuantumPulseSkin extends StatelessWidget {
  const _QuantumPulseSkin(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 14,
        staticFrame: 0.35,
        painterFor: (anim) => _QuantumPulsePainter(anim, isDark),
      );
}

class _QuantumPulsePainter extends CustomPainter {
  _QuantumPulsePainter(this.anim, this.isDark) : super(repaint: anim);
  final Animation<double> anim;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = anim.value;
    final phase = t * 2 * math.pi;

    // Anchor quantum core on upper-right (stays clear of text & cards)
    final center = Offset(w * 0.78, h * 0.24);
    final baseR = math.min(w * 0.24, h * 0.16).clamp(36.0, 96.0);

    // Gentle expanding shockwave rings
    for (int i = 0; i < 3; i++) {
      final wave = (t + i / 3) % 1.0;
      final radius = baseR * (0.4 + wave * 1.5);
      final alpha = math.sin(wave * math.pi) * (isDark ? 0.14 : 0.10);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = _kQuantumEmerald.withValues(alpha: alpha),
      );
    }

    // Core glow (single shader)
    final corePulse = 0.88 + 0.12 * math.sin(phase);
    canvas.drawCircle(
      center,
      baseR * 1.05 * corePulse,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _kQuantumEmerald.withValues(alpha: isDark ? 0.24 : 0.16),
            _kQuantumTeal.withValues(alpha: isDark ? 0.10 : 0.06),
            Colors.transparent,
          ],
        ).createShader(
            Rect.fromCircle(center: center, radius: baseR * 1.05 * corePulse)),
    );

    // 3 tilted orbiting elliptical rings with photon dots (no per-dot shaders)
    const tilts = [-0.45, 0.35, 1.05];
    for (int i = 0; i < tilts.length; i++) {
      final rx = baseR * (1.05 + i * 0.10);
      final ry = baseR * 0.38;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(tilts[i] + math.sin(phase + i) * 0.04);

      final ringColor = i == 1 ? _kQuantumTeal : _kQuantumEmerald;
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = ringColor.withValues(alpha: isDark ? 0.32 : 0.28),
      );

      final angle = phase * (i.isEven ? 1 : -1) + i * 2.1;
      final photon = Offset(math.cos(angle) * rx, math.sin(angle) * ry);
      canvas.drawCircle(
        photon,
        6.5,
        Paint()..color = ringColor.withValues(alpha: isDark ? 0.24 : 0.18),
      );
      canvas.drawCircle(
        photon,
        2.2,
        Paint()..color = Colors.white.withValues(alpha: isDark ? 0.88 : 0.78),
      );

      canvas.restore();
    }

    // Center nucleus
    canvas.drawCircle(
      center,
      4.2 * corePulse,
      Paint()..color = _kQuantumEmerald.withValues(alpha: isDark ? 0.78 : 0.65),
    );
    canvas.drawCircle(
      center,
      1.9,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );

    // Gentle floating energy dots across the page
    for (int i = 0; i < 8; i++) {
      final seed = i * 0.89;
      final sx = w * (0.08 + i * 0.115) + math.sin(phase + seed) * 5;
      final sy = h * (0.14 + (i * 29 % 70) / 100.0) + math.cos(phase + seed) * 4;
      final a = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(phase + seed));
      canvas.drawCircle(
        Offset(sx, sy),
        1.7 + (i % 2) * 0.6,
        Paint()
          ..color = (i.isEven ? _kQuantumEmerald : _kQuantumTeal)
              .withValues(alpha: (isDark ? 0.45 : 0.32) * a),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _QuantumPulsePainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _QuantumPulseTabDeco extends StatelessWidget {
  const _QuantumPulseTabDeco(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 14,
        staticFrame: 0.35,
        painterFor: (anim) => _QuantumTabPainter(anim, isDark),
      );
}

class _QuantumTabPainter extends CustomPainter {
  _QuantumTabPainter(this.anim, this.isDark) : super(repaint: anim);
  final Animation<double> anim;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final phase = anim.value * 2 * math.pi;
    final path = Path()..moveTo(0, h * 0.80);
    for (double x = 0; x <= w; x += 8) {
      final y = h * 0.80 + math.sin((x / w) * 2 * math.pi * 2 + phase) * 3.0;
      path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _kQuantumEmerald.withValues(alpha: isDark ? 0.28 : 0.20),
    );
  }

  @override
  bool shouldRepaint(covariant _QuantumTabPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
