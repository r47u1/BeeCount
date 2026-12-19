part of '../header_skins.dart';

// ============ Jade Horizon (Layered Golden-Jade Waves) ============
// Serene multi-layered harmonic aurora waves with warm champagne gold horizon
// bloom and softly pulsing floating orbs.
const Color _kJadePrimary = Color(0xFF00C896);
const Color _kJadeGold = Color(0xFFF59E0B);

class _JadeHorizonSkin extends StatelessWidget {
  const _JadeHorizonSkin(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 12,
        staticFrame: 0.40,
        painterFor: (anim) => _JadeHorizonPainter(anim, isDark),
      );
}

class _JadeHorizonPainter extends CustomPainter {
  _JadeHorizonPainter(this.anim, this.isDark) : super(repaint: anim);
  final Animation<double> anim;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = anim.value;
    final phase = t * 2 * math.pi;
    final bgRect = Offset.zero & size;

    // Background gradient
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [Color(0xFF041411), Color(0xFF08241C), Color(0xFF142818)]
              : const [Color(0xFFE3FFF7), Color(0xFFEEFCEB), Color(0xFFFFF6DC)],
        ).createShader(bgRect),
    );

    // Warm golden sun/horizon glow orbiting gently on upper-right
    final sun = Offset(
      w * (0.76 + 0.04 * math.sin(phase)),
      h * (0.28 + 0.03 * math.cos(phase)),
    );
    final sunR = math.max(w, h) * 0.42;
    canvas.drawCircle(
      sun,
      sunR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _kJadeGold.withValues(alpha: isDark ? 0.28 : 0.22),
            _kJadePrimary.withValues(alpha: isDark ? 0.14 : 0.10),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: sun, radius: sunR)),
    );

    // 3 flowing harmonic aurora wave fills
    final waveConfigs = [
      (0.46, 0.09, 1.0, 0.0, _kJadeGold, isDark ? 0.13 : 0.12),
      (0.58, 0.10, 1.0, 2.1, _kJadePrimary, isDark ? 0.18 : 0.14),
      (0.72, 0.08, 2.0, 4.2, _kJadeGold, isDark ? 0.14 : 0.11),
    ];

    for (final (yRatio, ampRatio, freq, offset, color, alpha) in waveConfigs) {
      final path = Path()..moveTo(0, h);
      for (double x = 0; x <= w; x += 8) {
        final norm = x / w;
        final y = h * yRatio +
            math.sin(norm * 2 * math.pi * freq + phase + offset) * (h * ampRatio);
        path.lineTo(x, y);
      }
      path.lineTo(w, h);
      path.close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: alpha),
              _kJadePrimary.withValues(alpha: alpha * 0.25),
              Colors.transparent,
            ],
          ).createShader(bgRect),
      );

      // Luminous crest edge line
      final edge = Path();
      for (double x = 0; x <= w; x += 8) {
        final norm = x / w;
        final y = h * yRatio +
            math.sin(norm * 2 * math.pi * freq + phase + offset) * (h * ampRatio);
        if (x == 0) {
          edge.moveTo(x, y);
        } else {
          edge.lineTo(x, y);
        }
      }
      canvas.drawPath(
        edge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = color.withValues(alpha: isDark ? 0.45 : 0.35),
      );
    }

    // Soft floating golden-jade orbs
    for (int i = 0; i < 6; i++) {
      final ox = w * (0.12 + i * 0.15) + math.sin(phase + i * 1.1) * 5;
      final oy = h * (0.22 + ((i * 31) % 40) / 100.0) + math.cos(phase + i) * 4;
      final pulse = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(phase * 2 + i * 1.7));
      final color = i.isEven ? _kJadeGold : _kJadePrimary;
      canvas.drawCircle(
        Offset(ox, oy),
        2.0,
        Paint()..color = color.withValues(alpha: (isDark ? 0.8 : 0.6) * pulse),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _JadeHorizonPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _JadeHorizonTabDeco extends StatelessWidget {
  const _JadeHorizonTabDeco(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 12,
        staticFrame: 0.40,
        painterFor: (anim) => _JadeTabPainter(anim, isDark),
      );
}

class _JadeTabPainter extends CustomPainter {
  _JadeTabPainter(this.anim, this.isDark) : super(repaint: anim);
  final Animation<double> anim;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final phase = anim.value * 2 * math.pi;
    final edge = Path()..moveTo(0, h * 0.78);
    for (double x = 0; x <= w; x += 6) {
      edge.lineTo(x, h * 0.78 + math.sin((x / w) * 2 * math.pi + phase) * 3.0);
    }
    canvas.drawPath(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..shader = LinearGradient(
          colors: [
            _kJadePrimary.withValues(alpha: isDark ? 0.35 : 0.25),
            _kJadeGold.withValues(alpha: isDark ? 0.40 : 0.28),
            _kJadePrimary.withValues(alpha: isDark ? 0.35 : 0.25),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _JadeTabPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
