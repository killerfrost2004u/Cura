import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

import '../constants/voice_assistant_status.dart';

class CuraOrb extends StatefulWidget {
  const CuraOrb(this.size,
      {super.key, this.cycles, this.state = VoiceAssistantStatus.idle});
  final VoiceAssistantStatus state;
  final double size;
  final int? cycles;
  @override
  State<CuraOrb> createState() => _CuraVoiceAssistantStatus();
}

class _CuraVoiceAssistantStatus extends State<CuraOrb>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2500));
  @override
  void didUpdateWidget(CuraOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _pulse.reset();
      _sync();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    if (const {
      VoiceAssistantStatus.success,
      VoiceAssistantStatus.offline,
      VoiceAssistantStatus.error
    }.contains(widget.state)) {
      _pulse.reset();
      return;
    }
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      _pulse.reset();
    } else if (!_pulse.isAnimating) {
      final thinking = widget.state == VoiceAssistantStatus.thinking;
      _pulse.duration = Duration(
          milliseconds: thinking
              ? 6000
              : widget.state == VoiceAssistantStatus.listening
                  ? 700
                  : 2500);
      _pulse.repeat(reverse: !thinking, count: widget.cycles);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
      width: widget.size,
      child: AspectRatio(aspectRatio: 1, child: _visual(context)));
  Widget _visual(BuildContext context) {
    final status = widget.state;
    final core = RepaintBoundary(
        child: CustomPaint(
            painter:
                _Core(Theme.of(context).colorScheme.surfaceContainerHigh)));
    final halo = CustomPaint(painter: _Halo(status));
    final scale = Tween(begin: 1.0, end: 1.035)
        .animate(_pulse.drive(CurveTween(curve: Curves.easeInOut)));
    final image = Stack(fit: StackFit.expand, children: [
      status == VoiceAssistantStatus.listening
          ? ScaleTransition(
              scale: Tween(begin: .89, end: 1.0).animate(_pulse), child: halo)
          : halo,
      status == VoiceAssistantStatus.thinking
          ? RotationTransition(turns: _pulse, child: core)
          : ScaleTransition(scale: scale, child: core),
      if (status == VoiceAssistantStatus.success ||
          status == VoiceAssistantStatus.error)
        Center(
            child: Icon(
                status == VoiceAssistantStatus.success
                    ? Icons.check_rounded
                    : Icons.error_outline,
                color: status == VoiceAssistantStatus.success
                    ? _mint
                    : const Color(0xfff87171),
                size: widget.size * .19))
    ]);
    if (status != VoiceAssistantStatus.offline) return image;
    return ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          .3,
          .59,
          .11,
          0,
          0,
          .3,
          .59,
          .11,
          0,
          0,
          .3,
          .59,
          .11,
          0,
          0,
          0,
          0,
          0,
          .78,
          0
        ]),
        child: image);
  }
}

const _mint = AppColors.orbMint,
    _cyan = AppColors.orbCyan,
    _blue = AppColors.orbBlue,
    _violet = AppColors.orbViolet;
const _center = Offset(150, 150);
Color _alpha(Color color, double alpha) => color.withValues(alpha: alpha);

class _Halo extends CustomPainter {
  const _Halo(this.status);
  final VoiceAssistantStatus status;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 300);
    canvas.drawCircle(
        _center,
        149,
        Paint()
          ..shader = RadialGradient(colors: [
            _alpha(_cyan, .21),
            _alpha(_blue, .11),
            _alpha(_blue, 0)
          ], stops: const [
            0,
            .7,
            1
          ]).createShader(Rect.fromCircle(center: _center, radius: 149)));
    final ring = Paint()..style = PaintingStyle.stroke;
    for (var i = 0; i < 3; i++) {
      ring.color = switch (status) {
        VoiceAssistantStatus.error => const Color(0xaff87171),
        VoiceAssistantStatus.success => _alpha(_mint, .68),
        _ => _alpha(_cyan, .24 - i * .055),
      };
      if (i == 1) {
        for (double a = 0; a < 2 * pi; a += 7 / 130) {
          canvas.drawArc(Rect.fromCircle(center: _center, radius: 130), a,
              2 / 130, false, ring);
        }
      } else {
        canvas.drawCircle(_center, 116 + i * 14.0, ring);
      }
    }
    const dots = [
      Offset(50, 55),
      Offset(253, 79),
      Offset(282, 166),
      Offset(79, 254),
      Offset(220, 253),
      Offset(28, 140)
    ];
    for (final (i, p) in dots.indexed) {
      canvas.drawCircle(p, i.isOdd ? 1.5 : 2.4,
          Paint()..color = _alpha(i.isOdd ? _blue : _mint, .65));
    }
  }

  @override
  bool shouldRepaint(_Halo old) => old.status != status;
}

class _Core extends CustomPainter {
  const _Core(this.surface);
  final Color surface;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 300);
    final box = Rect.fromCircle(center: _center, radius: 104);
    for (final gradient in [
      RadialGradient(
          center: const Alignment(-.16, -.02),
          radius: .62,
          colors: [surface, AppColors.ink, _alpha(_blue, .4)],
          stops: const [0, .6, 1]),
      RadialGradient(center: const Alignment(-.48, -.56), radius: .84, colors: [
        _alpha(_mint, .38),
        _alpha(_cyan, 0),
        _alpha(_violet, .12),
        _alpha(_violet, .3)
      ], stops: const [
        0,
        .44,
        .8,
        1
      ])
    ]) {
      canvas.drawOval(box, Paint()..shader = gradient.createShader(box));
    }
    final strand = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _alpha(_mint, .95),
          _cyan,
          _alpha(_blue, .48),
          _alpha(_violet, .96),
          _mint
        ],
        stops: const [
          0,
          .38,
          .64,
          .9,
          1
        ]);
    Paint stroke(Rect bounds, double width, double opacity) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = strand.createShader(bounds)
      ..color = _alpha(_mint, opacity);
    canvas.save();
    canvas.clipPath(Path()..addOval(box));
    // Reflect the previous cubic control point for the SVG smooth segment.
    for (var i = 0; i < 44; i++) {
      final k = i / 43;
      final path = Path()
        ..moveTo(39 + k * 23, 125 + k * 86)
        ..cubicTo(90 + k * 40, 198 - k * 184, 90 + k * 94, 25 + k * 27,
            160 + k * 51, 90 + k * 40)
        ..cubicTo(230 + k * 8, 155 + k * 53, 237 - k * 63, 238 + k * 20,
            270 - k * 25, 147 + k * 64);
      canvas.drawPath(
          path,
          stroke(path.getBounds(), i % 7 == 0 ? 1.7 : .83,
              .35 + sin(k * pi) * .46));
    }
    for (var i = 0; i < 16; i++) {
      canvas.save();
      canvas.translate(150, 150);
      canvas.rotate((119 + i * 3) * pi / 180);
      final oval = Rect.fromCenter(
          center: const Offset(1, 0),
          width: 134 + i * 4.0,
          height: 40 + i * 6.0);
      canvas.drawOval(oval, stroke(oval, .7, .24));
      canvas.restore();
    }
    canvas.restore();
    canvas.drawOval(box, stroke(box, 1.6, 1));
  }

  @override
  bool shouldRepaint(_Core old) => old.surface != surface;
}
