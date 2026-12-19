part of '../header_skins.dart';

// ============ Emerald Aurora (Golden-Green Northern Lights) ============
// Sweeping emerald-to-gold aurora curtains with rising golden firefly dust
// and a serene northern-lights glow across both header and floating tab bar.
const Color _kAuroraEmerald = Color(0xFF10B981);
const Color _kAuroraGold = Color(0xFFFBBF24);
const Color _kAuroraMint = Color(0xFF34D399);

class _EmeraldAuroraSkin extends StatelessWidget {
  const _EmeraldAuroraSkin(this.isDark);
  final bool isDark;

  @override
  Widget build(BuildContext context) => _AnimSkinShell(
        seconds: 14,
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

    // Deep pine-emerald night sky / airy mint-gold daylight
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF03100C), Color(0xFF062119), Color(0xFF0D2618)]
              : const [Color(0xFFE7FFF5), Color(0xFFF1FCE9), Color(0xFFFFF8DF)],
        ).createShader(bgRect),
    );

    // Sweeping vertical aurora curtains (3 layered ribbons)
    for (int i = 0; i < 3; i++) {
      final baseX = w * (0.20 + i * 0.30) + math.sin(phase + i * 1.9) * (w * 0.05);
      final bandW = w * (0.34 - i * 0.04);
      final path = Path()
        ..moveTo(baseX - bandW * 0.5, 0)
        ..cubicTo(
          baseX - bandW * 0.2 + math.sin(phase + i) * 18,
          h * 0.35,
          baseX + bandW * 0.3 + math.cos(phase + i) * 20,
          h * 0.65,
          baseX - bandW * 0.1,
          h,
        )
        ..lineTo(baseX + bandW * 0.5, h)
        ..cubicTo(
          baseX + bandW * 0.6 + math.cos(phase + i) * 16,
          h * 0.65,
          baseX + bandW * 0.2 + math.sin(phase + i) * 18,
          h * 0.35,
          baseX + bandW * 0.35,
          0,
        )
        ..close();

      final colorA = i == 1 ? _kAuroraGold : _kAuroraEmerald;
      final colorB = i == 2 ? _kAuroraGold : _kAuroraMint;
      final shimmer = 0.72 + 0.28 * math.sin(phase * 2 + i * 2.1);

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              colorA.withValues(alpha: (isDark ? 0.26 : 0.19) * shimmer),
              colorB.withValues(alpha: (isDark ? 0.22 : 0.16) * shimmer),
              Colors.transparent,
            ],
            stops: const [0.0, 0.36, 0.72, 1.0],
          ).createShader(bgRect),
      );
    }

    // Diagonal golden-green aurora crest sweep
    final crest = Path()..moveTo(0, h * 0.62);
    for (double x = 0; x <= w; x += 8) {
      final norm = x / w;
      final y = h * 0.52 +
          math.sin(norm * 2 * math.pi * 1.0 + phase) * (h * 0.14) +
          math.cos(norm * 2 * math.pi * 2.0 - phase) * (h * 0.04);
      crest.lineTo(x, y);
    }
    canvas.drawPath(
      crest,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            _kAuroraEmerald.withValues(alpha: isDark ? 0.24 : 0.16),
            _kAuroraGold.withValues(alpha: isDark ? 0.28 : 0.20),
            _kAuroraMint.withValues(alpha: isDark ? 0.22 : 0.15),
            Colors.transparent,
          ],
        ).createShader(bgRect),
    );

    // Rising golden firefly stardust
    for (int i = 0; i < 12; i++) {
      final seed = i * 1.37;
      final progress = (t + (i * 0.19)) % 1.0;
      final px = w * (((i * 61) % 90 + 5) / 100.0) + math.sin(phase + seed) * 6;
      final py = h * (1.05 - progress * 1.10);
      final fade = math.sin(progress * math.pi);
      final color = i.isEven ? _kAuroraGold : _kAuroraMint;
      final r = i % 3 == 0 ? 2.1 : 1.4;
      canvas.drawCircle(
        Offset(px, py),
        r * 4.0,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: (isDark ? 0.42 : 0.28) * fade),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: Offset(px, py), radius: r * 4.0)),
      );
      canvas.drawCircle(
        Offset(px, py),
        r * 0.75,
        Paint()..color = color.withValues(alpha: (isDark ? 0.92 : 0.72) * fade),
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
        seconds: 14,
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
    final x = w * (0.5 + 0.42 * math.sin(anim.value * 2 * math.pi));
    final c = Offset(x, h * 0.5);
    canvas.drawCircle(
      c,
      h * 1.5,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _kAuroraGold.withValues(alpha: isDark ? 0.22 : 0.16),
            _kAuroraEmerald.withValues(alpha: isDark ? 0.16 : 0.12),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: h * 1.5)),
    );
  }

  @override
  bool shouldRepaint(covariant _EmeraldAuroraTabPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
