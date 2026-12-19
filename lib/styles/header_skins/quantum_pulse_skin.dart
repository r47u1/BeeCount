part of '../header_skins.dart';

// ============ Quantum Pulse (Holographic Atom & Energy Rings) ============
// Tilted orbiting energy ellipses with racing photon particles, pulsing core,
// and soft floating emerald-teal sparks.
const Color _kQuantumEmerald = Color(0xFF00E676);
const Color _kQuantumTeal = Color(0xFF00BFA5);

class _QuantumPulseSkin extends StatelessWidget {
  const _QuantumPulseSkin(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 12,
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

    // Background gradient
    final bgRect = Offset.zero & size;
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF020C0A), Color(0xFF041A16), Color(0xFF072522)]
              : const [Color(0xFFE6FFF4), Color(0xFFEAFFFA), Color(0xFFE0F7F4)],
        ).createShader(bgRect),
    );

    // Anchor quantum core on the right side (stays clear of left titles)
    final center = Offset(w * 0.78, h * 0.48);
    final baseR = math.min(w * 0.24, h * 0.46).clamp(32.0, 92.0);

    // Pulsing expanding shockwave rings
    for (int i = 0; i < 3; i++) {
      final wave = (t + i / 3) % 1.0;
      final radius = baseR * (0.35 + wave * 1.45);
      final alpha = (1.0 - wave) * (isDark ? 0.22 : 0.16);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = _kQuantumEmerald.withValues(alpha: alpha),
      );
    }

    // Core glow
    final corePulse = 0.8 + 0.2 * math.sin(phase * 2);
    canvas.drawCircle(
      center,
      baseR * 0.9 * corePulse,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _kQuantumEmerald.withValues(alpha: isDark ? 0.42 : 0.25),
            _kQuantumTeal.withValues(alpha: isDark ? 0.16 : 0.10),
            Colors.transparent,
          ],
        ).createShader(
            Rect.fromCircle(center: center, radius: baseR * 0.9 * corePulse)),
    );

    // 3 tilted orbiting elliptical rings with photon dots
    const tilts = [-0.45, 0.35, 1.05];
    for (int i = 0; i < tilts.length; i++) {
      final rx = baseR * (1.05 + i * 0.10);
      final ry = baseR * 0.38;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(tilts[i] + math.sin(phase + i) * 0.06);

      final ringColor = i == 1 ? _kQuantumTeal : _kQuantumEmerald;
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = ringColor.withValues(alpha: isDark ? 0.48 : 0.42),
      );

      // Orbiting photon particle
      final angle = phase * (i.isEven ? 1 : -1) + i * 2.1;
      final px = math.cos(angle) * rx;
      final py = math.sin(angle) * ry;
      final photon = Offset(px, py);
      canvas.drawCircle(
        photon,
        9,
        Paint()
          ..shader = RadialGradient(
            colors: [
              ringColor.withValues(alpha: isDark ? 0.78 : 0.55),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: photon, radius: 9)),
      );
      canvas.drawCircle(
        photon,
        2.5,
        Paint()..color = Colors.white.withValues(alpha: isDark ? 0.95 : 0.85),
      );

      canvas.restore();
    }

    // Center bright nucleus
    canvas.drawCircle(
      center,
      4.5 * corePulse,
      Paint()..color = _kQuantumEmerald.withValues(alpha: isDark ? 0.92 : 0.75),
    );
    canvas.drawCircle(
      center,
      2.1,
      Paint()..color = Colors.white.withValues(alpha: 0.95),
    );

    // Floating energy particles scattered softly across the header
    for (int i = 0; i < 8; i++) {
      final seed = i * 0.89;
      final sx = w * (0.06 + (i * 0.11)) + math.sin(phase + seed) * 5;
      final sy = h * ((0.18 + (i * 29 % 68) / 100)) + math.cos(phase + seed) * 4;
      final a = 0.25 + 0.55 * (0.5 + 0.5 * math.sin(phase * 2 + seed));
      canvas.drawCircle(
        Offset(sx, sy),
        1.6 + (i % 2) * 0.8,
        Paint()
          ..color = (i.isEven ? _kQuantumEmerald : _kQuantumTeal)
              .withValues(alpha: (isDark ? 0.7 : 0.5) * a),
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
        seconds: 12,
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
    final path = Path()..moveTo(0, h * 0.82);
    for (double x = 0; x <= w; x += 6) {
      final y = h * 0.82 + math.sin((x / w) * 2 * math.pi * 2 + phase) * 3.5;
      path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = _kQuantumEmerald.withValues(alpha: isDark ? 0.32 : 0.22),
    );
  }

  @override
  bool shouldRepaint(covariant _QuantumTabPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
