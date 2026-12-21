import 'dart:math' as math;

import 'package:bellora/theme/bellora_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Two hairline rings, champagne and wine, that slowly drift together and
/// apart: two people meeting on purpose. Decorative only.
class MeetingRings extends StatefulWidget {
  const MeetingRings({super.key, this.height = 150, this.arrive = false});

  final double height;

  /// When true, the rings start apart and settle together once on first build.
  final bool arrive;

  @override
  State<MeetingRings> createState() => _MeetingRingsState();
}

class _MeetingRingsState extends State<MeetingRings>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );
  late final AnimationController _arrival = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
    value: widget.arrive ? 0 : 1,
  );
  late final Animation<double> _arrivalCurve = CurvedAnimation(
    parent: _arrival,
    curve: Curves.easeOutCubic,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 0.5; // a still, gently overlapping pose
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
    if (widget.arrive && _arrival.value == 0) {
      if (reduceMotion) {
        _arrival.value = 1;
      } else {
        _arrival.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _arrival.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = BelloraColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: Listenable.merge([_controller, _arrivalCurve]),
          builder: (context, _) {
            // 0 → 1 → 0 smoothly.
            final t = (1 - math.cos(_controller.value * 2 * math.pi)) / 2;
            return CustomPaint(
              painter: _RingsPainter(
                t: t,
                arrival: _arrivalCurve.value,
                gold: colors.gold,
                wine: colors.accent,
                wash: colors.accentTint,
                dark: dark,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  _RingsPainter({
    required this.t,
    required this.arrival,
    required this.gold,
    required this.wine,
    required this.wash,
    required this.dark,
  });

  final double t;
  final double arrival;
  final Color gold;
  final Color wine;
  final Color wash;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.height * 0.36;
    final centre = Offset(size.width / 2, size.height / 2);
    // Arrival: start further apart (extra 0.6r) and ease in.
    // Gap between centres goes from 1.25r (apart) to 0.75r (overlapping).
    final gap = radius * (1.25 - 0.5 * t) + radius * 0.6 * (1 - arrival);
    final left = centre.translate(-gap / 2, 0);
    final right = centre.translate(gap / 2, 0);
    final fade = 0.3 + 0.7 * arrival;

    // Soft warm glow behind, strongest when the rings meet.
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          wine.withValues(alpha: ((dark ? 0.16 : 0.10) + 0.06 * t) * fade),
          wine.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: centre, radius: radius * 2.1));
    canvas.drawCircle(centre, radius * 2.1, glow);

    // Faint wash in the overlap.
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: left, radius: radius)),
    );
    canvas.drawCircle(
      right,
      radius,
      Paint()..color = wash.withValues(alpha: (dark ? 0.55 : 0.8) * fade),
    );
    canvas.restore();

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..isAntiAlias = true;
    canvas.drawCircle(
      left,
      radius,
      stroke..color = gold.withValues(alpha: 0.85 * fade),
    );
    canvas.drawCircle(
      right,
      radius,
      stroke..color = wine.withValues(alpha: 0.75 * fade),
    );

    // One tiny champagne dot where the rings cross at the top, only as they meet.
    if (t > 0.2) {
      final half = gap / 2;
      if (half < radius) {
        final y = math.sqrt(radius * radius - half * half);
        canvas.drawCircle(
          centre.translate(0, -y),
          2.2,
          Paint()
            ..color = gold.withValues(
              alpha: ((t - 0.2) / 0.8).clamp(0, 1) * fade,
            ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.t != t ||
      old.arrival != arrival ||
      old.gold != gold ||
      old.wine != wine ||
      old.wash != wash ||
      old.dark != dark;
}
