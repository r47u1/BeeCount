part of '../header_skins.dart';

// ============ Emerald Aurora (Smooth Golden-Green Northern Lights) ============
// Optimized for 60/120Hz: no opaque full-screen bg fill, gentle shimmering
// curtains, and zero per-particle shader allocations inside draw loops.
const Color _kAuroraEmerald = Color(0xFF10B981);
const Color _kAuroraGold = Color(0xFFFBBF24);
const Color _kAuroraMint = Color(0xFF34D399);

class _EmeraldAuroraSkin extends StatelessWidget {
  const _EmeraldAuroraSkin(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 16,
        staticFrame: 0.30,
        painterFor: (anim) => _EmeraldAuroraPainter(anim, isDark),
      );
}

class _EmeraldAuroraPainter extends CustomPainter {
  _EmeraldAuroraPainter(this.anim, this.isDark) : super(repaint: anim);
  final Animation<double> anim;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = anim.value;
    final phase = t * 2 * math.pi;
    final bgRect = Offset.zero & size;

    // Sweeping vertical aurora curtains (3 gentle layered ribbons)
    for (int i = 0; i < 3; i++) {
      final baseX = w * (0.18 + i * 0.32) + math.sin(phase + i * 1.9) * (w * 0.04);
      final bandW = w * (0.34 - i * 0.04);
      final path = Path()
        ..moveTo(baseX - bandW * 0.5, 0)
        ..cubicTo(
          baseX - bandW * 0.2 + math.sin(phase + i) * 14,
          h * 0.32,
          baseX + bandW * 0.3 + math.cos(phase + i) * 16,
          h * 0.65,
          baseX - bandW * 0.1,
          h,
        )
        ..lineTo(baseX + bandW * 0.5, h)
        ..cubicTo(
          baseX + bandW * 0.6 + math.cos(phase + i) * 14,
          h * 0.65,
          baseX + bandW * 0.2 + math.sin(phase + i) * 14,
          h * 0.32,
          baseX + bandW * 0.35,
          0,
        )
        ..close();

      final colorA = i == 1 ? _kAuroraGold : _kAuroraEmerald;
      final colorB = i == 2 ? _kAuroraGold : _kAuroraMint;
      final shimmer = 0.78 + 0.22 * math.sin(phase + i * 2.1);

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              colorA.withValues(alpha: (isDark ? 0.18 : 0.13) * shimmer),
              colorB.withValues(alpha: (isDark ? 0.14 : 0.10) * shimmer),
              Colors.transparent,
            ],
            stops: const [0.0, 0.35, 0.72, 1.0],
          ).createShader(bgRect),
      );
    }

    // Smooth golden-green aurora crest sweep
    final crest = Path()..moveTo(0, h * 0.36);
    for (double x = 0; x <= w; x += 12) {
      final norm = x / w;
      final y = h * 0.34 + math.sin(norm * 2 * math.pi + phase) * (h * 0.08);
      crest.lineTo(x, y);
    }
    canvas.drawPath(
      crest,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            _kAuroraEmerald.withValues(alpha: isDark ? 0.16 : 0.11),
            _kAuroraGold.withValues(alpha: isDark ? 0.20 : 0.14),
            _kAuroraMint.withValues(alpha: isDark ? 0.14 : 0.10),
            Colors.transparent,
          ],
        ).createShader(bgRect),
    );

    // Rising golden firefly dust (concentric circles = zero shader churn)
    for (int i = 0; i < 10; i++) {
      final seed = i * 1.37;
      final progress = (t + (i * 0.19)) % 1.0;
      final px = w * (((i * 61) % 90 + 5) / 100.0) + math.sin(phase + seed) * 5;
      final py = h * (1.02 - progress * 1.04);
      final fade = math.sin(progress * math.pi);
      final color = i.isEven ? _kAuroraGold : _kAuroraMint;
      final r = i % 3 == 0 ? 2.0 : 1.4;
      canvas.drawCircle(
        Offset(px, py),
        r * 3.0,
        Paint()..color = color.withValues(alpha: (isDark ? 0.14 : 0.10) * fade),
      );
      canvas.drawCircle(
        Offset(px, py),
        r * 0.85,
        Paint()..color = color.withValues(alpha: (isDark ? 0.72 : 0.56) * fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EmeraldAuroraPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _EmeraldAuroraTabDeco extends StatelessWidget {
  const _EmeraldAuroraTabDeco(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 16,
        staticFrame: 0.30,
        painterFor: (anim) => _EmeraldAuroraTabPainter(anim, isDark),
      );
}

class _EmeraldAuroraTabPainter extends CustomPainter {
  _EmeraldAuroraTabPainter(this.anim, this.isDark) : super(repaint: anim);
  final Animation<double> anim;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final x = w * (0.5 + 0.40 * math.sin(anim.value * 2 * math.pi));
    final c = Offset(x, h * 0.5);
    canvas.drawCircle(
      c,
      h * 1.4,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _kAuroraGold.withValues(alpha: isDark ? 0.18 : 0.12),
            _kAuroraEmerald.withValues(alpha: isDark ? 0.13 : 0.09),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: h * 1.4)),
    );
  }

  @override
  bool shouldRepaint(covariant _EmeraldAuroraTabPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
