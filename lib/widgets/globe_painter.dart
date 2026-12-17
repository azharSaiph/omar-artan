import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/brand_colors.dart';
import '../data/film_scenes.dart';

/// Draws a rotating globe with a flight arc between cities.
///
/// The globe is drawn procedurally, so it needs no textures and no internet.
/// It repaints on every animation tick through [progress].
class GlobePainter extends CustomPainter {
  GlobePainter({required this.route, required this.progress})
      : super(repaint: progress);

  final List<City> route;
  final Animation<double> progress; // 0 → 1 across the whole scene

  static const _deg = math.pi / 180;
  static const _arcSteps = 60;

  @override
  void paint(Canvas canvas, Size size) {
    if (route.length < 2) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.40;

    final legs = route.length - 1;
    final scaled = progress.value * legs;
    final segment = math.min(scaled.floor(), legs - 1);
    final t = scaled - segment;
    final from = route[segment];
    final to = route[segment + 1];

    // Turn the globe so the active leg faces the viewer.
    final focus = _greatCircle(from, to, 0.5);
    final lat0 = focus.$1;
    final lon0 = focus.$2;

    // Orthographic projection centred on (lat0, lon0).
    // Returns null when the point is on the far side of the globe.
    Offset? project(double lat, double lon, [double lift = 0]) {
      final phi = lat * _deg;
      final lam = lon * _deg;
      final phi0 = lat0 * _deg;
      final lam0 = lon0 * _deg;
      final cosC = math.sin(phi0) * math.sin(phi) +
          math.cos(phi0) * math.cos(phi) * math.cos(lam - lam0);
      if (cosC < -0.02) return null;

      final r = radius * (1 + lift);
      final x = r * math.cos(phi) * math.sin(lam - lam0);
      final y = r *
          (math.cos(phi0) * math.sin(phi) -
              math.sin(phi0) * math.cos(phi) * math.cos(lam - lam0));
      return Offset(center.dx + x, center.dy - y);
    }

    // Draws a polyline, lifting the pen whenever a point is hidden.
    void stroke(List<(double, double, double)> points, Paint paint) {
      final path = Path();
      var penDown = false;
      for (final p in points) {
        final o = project(p.$1, p.$2, p.$3);
        if (o == null) {
          penDown = false;
          continue;
        }
        if (penDown) {
          path.lineTo(o.dx, o.dy);
        } else {
          path.moveTo(o.dx, o.dy);
          penDown = true;
        }
      }
      canvas.drawPath(path, paint);
    }

    // Coral atmosphere glow.
    canvas.drawCircle(
      center,
      radius + 4,
      Paint()
        ..color = const Color(0x55F7494D)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Globe body: coral highlight fading into dark maroon.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 0.95,
          colors: const [
            Color(0x88F7494D),
            Brand.darkMaroon,
            Color(0xFF000000),
          ],
          stops: const [0.0, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Latitude and longitude grid in white.
    final grid = Paint()
      ..color = const Color(0x33FEFEFE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    for (var lat = -60; lat <= 60; lat += 30) {
      stroke([
        for (var lon = -180; lon <= 180; lon += 3)
          (lat.toDouble(), lon.toDouble(), 0.0),
      ], grid);
    }
    for (var lon = -180; lon < 180; lon += 30) {
      stroke([
        for (var lat = -90; lat <= 90; lat += 3)
          (lat.toDouble(), lon.toDouble(), 0.0),
      ], grid);
    }

    // Flight arcs: completed legs in full, the active leg up to the aircraft.
    final arcPaint = Paint()
      ..color = Brand.coralRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < legs; i++) {
      final drawnTo = i < segment ? 1.0 : (i == segment ? t : 0.0);
      if (drawnTo <= 0) continue;
      final samples = <(double, double, double)>[];
      for (var s = 0; s <= _arcSteps; s++) {
        final u = s / _arcSteps;
        if (u > drawnTo) break;
        samples.add(_arcSample(route[i], route[i + 1], u));
      }
      stroke(samples, arcPaint);
    }

    // City markers in white.
    final dotPaint = Paint()..color = Brand.white;
    for (final city in route) {
      final p = project(city.lat, city.lon);
      if (p != null) canvas.drawCircle(p, 3.5, dotPaint);
    }

    // Aircraft: a white dot with a coral glow at its position on the arc.
    final plane = _arcSample(from, to, t);
    final planePos = project(plane.$1, plane.$2, plane.$3);
    if (planePos != null) {
      canvas.drawCircle(
        planePos,
        8,
        Paint()
          ..color = const Color(0x88F7494D)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawCircle(planePos, 3.8, Paint()..color = Brand.white);
    }
  }

  @override
  bool shouldRepaint(covariant GlobePainter oldDelegate) =>
      !identical(oldDelegate.route, route);

  // ---- Geometry helpers ----

  /// Point on the great circle from [a] to [b] at fraction [u], lifted above the surface.
  static (double, double, double) _arcSample(City a, City b, double u) {
    final p = _greatCircle(a, b, u);
    return (p.$1, p.$2, math.sin(math.pi * u) * 0.13);
  }

  /// Spherical interpolation between two cities. Returns (lat, lon) in degrees.
  static (double, double) _greatCircle(City a, City b, double u) {
    final va = _unit(a.lat, a.lon);
    final vb = _unit(b.lat, b.lon);
    final dot = _clamp(
      va[0] * vb[0] + va[1] * vb[1] + va[2] * vb[2],
      -1,
      1,
    );
    final omega = math.acos(dot);

    var x = va[0];
    var y = va[1];
    var z = va[2];
    if (omega > 1e-6) {
      final s = math.sin(omega);
      final w1 = math.sin((1 - u) * omega) / s;
      final w2 = math.sin(u * omega) / s;
      x = w1 * va[0] + w2 * vb[0];
      y = w1 * va[1] + w2 * vb[1];
      z = w1 * va[2] + w2 * vb[2];
    }
    final lat = math.asin(_clamp(z, -1, 1)) / _deg;
    final lon = math.atan2(y, x) / _deg;
    return (lat, lon);
  }

  static List<double> _unit(double lat, double lon) {
    final p = lat * _deg;
    final l = lon * _deg;
    return [math.cos(p) * math.cos(l), math.cos(p) * math.sin(l), math.sin(p)];
  }

  static double _clamp(double v, double lo, double hi) =>
      v < lo ? lo : (v > hi ? hi : v);
}
