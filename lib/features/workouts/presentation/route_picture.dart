import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';

/// The shape of the route. It needs no map tiles, so it works offline.
class RoutePicture extends StatelessWidget {
  const RoutePicture(this.route, {super.key});

  final List<List<GeoPoint>> route;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Your route so far',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: CustomPaint(
          size: Size.infinite,
          painter: _RoutePainter(
            route,
            colors.onSurface,
            colors.primaryContainer,
          ),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter(this.route, this.lineColor, this.positionColor);

  /// About 200 m. Keeps the first few points from filling the whole picture.
  static const _smallestSpan = 0.002;

  final List<List<GeoPoint>> route;
  final Color lineColor;
  final Color positionColor;

  @override
  void paint(Canvas canvas, Size size) {
    final points = route.expand((line) => line).toList();
    if (points.isEmpty) return;

    final lats = points.map((p) => p.lat);
    final lngs = points.map((p) => p.lng);
    final midLat = (lats.reduce(min) + lats.reduce(max)) / 2;
    final midLng = (lngs.reduce(min) + lngs.reduce(max)) / 2;
    // A degree of longitude gets shorter away from the equator.
    final shrink = cos(midLat * pi / 180);
    final height = max(lats.reduce(max) - lats.reduce(min), _smallestSpan);
    final width = max(
      (lngs.reduce(max) - lngs.reduce(min)) * shrink,
      _smallestSpan,
    );
    final scale = min(size.width / width, size.height / height);

    Offset place(GeoPoint p) => size.center(
      Offset(
        (p.lng - midLng) * shrink * scale,
        // North is up, but y grows downwards on a screen.
        (midLat - p.lat) * scale,
      ),
    );

    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final line in route) {
      if (line.isEmpty) continue;
      canvas.drawPath(
        Path()..addPolygon(line.map(place).toList(), false),
        paint,
      );
    }
    canvas.drawCircle(place(points.last), 9, Paint()..color = positionColor);
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.route != route || old.lineColor != lineColor;
}
