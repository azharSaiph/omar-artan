import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/brand_colors.dart';
import '../data/film_scenes.dart';
import 'globe_painter.dart';

/// One chapter of the film: full-bleed background, visual, and text panel.
/// Built for phone portrait. The visual sits on top and the text below it.
class SceneView extends StatelessWidget {
  const SceneView({super.key, required this.scene, required this.clock});

  final FilmScene scene;
  final Animation<double> clock; // 0 → 1 across the scene's duration

  @override
  Widget build(BuildContext context) {
    final headerSpace = MediaQuery.paddingOf(context).top + 64;
    final visualHeight = MediaQuery.sizeOf(context).height * 0.36;

    return Stack(
      fit: StackFit.expand,
      children: [
        _Background(scene: scene, clock: clock),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: headerSpace),
            if (scene.hasVisual)
              SizedBox(height: visualHeight, child: _buildVisual()),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 160),
                child: _TextPanel(scene: scene),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVisual() {
    if (scene.route.isNotEmpty) {
      return Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: GlobePainter(route: scene.route, progress: clock),
            ),
          ),
          Positioned(
            top: 4,
            left: 12,
            right: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final city in scene.route) _RouteChip(city: city),
              ],
            ),
          ),
        ],
      );
    }
    if (scene.welcomeImage != null) {
      return _PhotoFrame(asset: scene.welcomeImage!);
    }
    return _PhotoFrame(asset: scene.portrait!, caption: scene.caption);
  }
}

class _Background extends StatelessWidget {
  const _Background({required this.scene, required this.clock});

  final FilmScene scene;
  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    final fallback = const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [Color(0x88F7494D), Brand.darkMaroon],
          radius: 0.9,
        ),
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        if (scene.background == null)
          fallback
        else
          AnimatedBuilder(
            animation: clock,
            // Slow zoom, like the original web version.
            builder: (context, child) =>
                Transform.scale(scale: 1 + 0.13 * clock.value, child: child),
            child: Image.asset(
              scene.background!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
          ),
        // Dark maroon overlay so text stays readable.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xAA5E0014), Brand.darkMaroon],
            ),
          ),
        ),
      ],
    );
  }
}

class _RouteChip extends StatelessWidget {
  const _RouteChip({required this.city});

  final City city;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xDD5E0014),
        border: Border.all(color: Brand.coralRed),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${city.flag} ${city.name}',
        style: const TextStyle(
          fontSize: 10,
          letterSpacing: 1.5,
          color: Brand.white,
        ),
      ),
    );
  }
}

class _PhotoFrame extends StatelessWidget {
  const _PhotoFrame({required this.asset, this.caption});

  final String asset;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Brand.coralRed),
          boxShadow: const [BoxShadow(color: Colors.black, blurRadius: 30)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                asset,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _MissingImage(path: asset),
              ),
              if (caption != null)
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xEE5E0014)],
                      ),
                    ),
                    child: Text(
                      caption!,
                      style: const TextStyle(
                        color: Brand.white,
                        fontSize: 11,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissingImage extends StatelessWidget {
  const _MissingImage({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Brand.darkMaroon,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Text(
        'Add image:\n$path',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Brand.white, fontSize: 12),
      ),
    );
  }
}

class _TextPanel extends StatelessWidget {
  const _TextPanel({required this.scene});

  final FilmScene scene;

  @override
  Widget build(BuildContext context) {
    const headline = TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w900,
      height: 1.0,
      color: Brand.white,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          scene.kicker.toUpperCase(),
          style: const TextStyle(
            color: Brand.coralRed,
            fontSize: 12,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 14),
        Text(scene.headline, style: headline),
        if (scene.accent.isNotEmpty)
          Text(scene.accent, style: headline.copyWith(color: Brand.coralRed)),
        const SizedBox(height: 16),
        Text(
          scene.body,
          style: const TextStyle(
            color: Brand.white,
            fontSize: 17,
            height: 1.6,
          ),
        ),
        if (scene.tag != null) ...[
          const SizedBox(height: 16),
          _Pill(text: scene.tag!),
        ],
        if (scene.stamp != null) ...[
          const SizedBox(height: 20),
          _Stamp(text: scene.stamp!),
        ],
        if (scene.disclaimer != null) ...[
          const SizedBox(height: 10),
          Text(
            scene.disclaimer!,
            style: const TextStyle(color: Brand.white, fontSize: 12),
          ),
        ],
        if (scene.awardTitle != null) ...[
          const SizedBox(height: 20),
          _AwardBox(title: scene.awardTitle!, detail: scene.awardDetail ?? ''),
        ],
        if (scene.footerLine != null) ...[
          const SizedBox(height: 20),
          Text(
            scene.footerLine!,
            style: const TextStyle(
              color: Brand.coralRed,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          border: Border.all(color: Brand.coralRed),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Brand.white,
            fontSize: 11,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Transform.rotate(
        angle: -3 * math.pi / 180,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xAA5E0014),
            border: Border.all(color: Brand.coralRed, width: 2),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: Brand.coralRed,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
            ),
          ),
        ),
      ),
    );
  }
}

class _AwardBox extends StatelessWidget {
  const _AwardBox({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xDD5E0014),
        border: Border.all(color: Brand.coralRed),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Brand.coralRed,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            detail,
            style: const TextStyle(color: Brand.white, height: 1.6),
          ),
        ],
      ),
    );
  }
}
