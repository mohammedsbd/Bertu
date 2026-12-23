import 'dart:math';

import 'package:material_ui/material_ui.dart';

typedef Ring = ({double value, Color color});

/// Rings inside each other, the first one outside. A value of 1 is full.
class ProgressRings extends StatelessWidget {
  const ProgressRings({
    required this.rings,
    this.size = 120,
    this.strokeWidth = 12,
    this.child,
    super.key,
  });

  final List<Ring> rings;
  final double size;
  final double strokeWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final track = Theme.of(context).colorScheme.surfaceContainerHighest;
    final still = MediaQuery.disableAnimationsOf(context);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final (index, ring) in rings.indexed)
            Padding(
              padding: EdgeInsets.all(index * (strokeWidth + 4)),
              child: TweenAnimationBuilder(
                tween: Tween(begin: 0.0, end: ring.value.clamp(0.0, 1.0)),
                duration: Duration(milliseconds: still ? 0 : 300),
                curve: Curves.easeOut,
                builder: (context, value, _) => CustomPaint(
                  size: Size.infinite,
                  painter: _RingPainter(value, ring.color, track, strokeWidth),
                ),
              ),
            ),
          ?child,
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.value, this.color, this.track, this.strokeWidth);

  final double value;
  final Color color;
  final Color track;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final area = (Offset.zero & size).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(area, 0, 2 * pi, false, paint..color = track);
    if (value > 0) {
      // Start at the top, not on the right.
      canvas.drawArc(
        area,
        -pi / 2,
        2 * pi * value,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}
