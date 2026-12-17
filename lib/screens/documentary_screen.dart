import 'package:flutter/material.dart';

import '../data/brand_colors.dart';
import '../data/film_scenes.dart';
import '../widgets/scene_view.dart';

/// Auto-playing documentary player: 10 seconds per chapter, with
/// back / pause / next / replay controls and a progress bar.
class DocumentaryScreen extends StatefulWidget {
  const DocumentaryScreen({super.key});

  @override
  State<DocumentaryScreen> createState() => _DocumentaryScreenState();
}

class _DocumentaryScreenState extends State<DocumentaryScreen>
    with SingleTickerProviderStateMixin {
  static const _sceneDuration = Duration(seconds: 10);

  late final AnimationController _clock;
  int _index = 0;
  bool _playing = true;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(vsync: this, duration: _sceneDuration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _go(1);
      });
    _clock.forward();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _go(int step) {
    setState(() => _index = (_index + step + scenes.length) % scenes.length);
    if (_playing) {
      _clock.forward(from: 0);
    } else {
      _clock.value = 0;
    }
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _clock.forward();
    } else {
      _clock.stop();
    }
  }

  void _replay() {
    setState(() {
      _index = 0;
      _playing = true;
    });
    _clock.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Brand.darkMaroon,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 1300),
              child: SceneView(
                key: ValueKey(_index),
                scene: scenes[_index],
                clock: _clock,
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _Header(index: _index),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedBuilder(
              animation: _clock,
              builder: (context, child) => LinearProgressIndicator(
                value: _clock.value,
                minHeight: 4,
                color: Brand.coralRed,
                backgroundColor: Colors.transparent,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ColoredBox(
              color: Brand.darkMaroon,
              child: SafeArea(
              top: false,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ControlButton(label: '← BACK', onPressed: () => _go(-1)),
                  _ControlButton(
                    label: _playing ? 'PAUSE' : 'PLAY',
                    onPressed: _togglePlay,
                  ),
                  _ControlButton(label: 'NEXT →', onPressed: () => _go(1)),
                  _ControlButton(label: 'REPLAY ↻', onPressed: _replay),
                ],
              ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final current = (index + 1).toString().padLeft(2, '0');
    final total = scenes.length.toString().padLeft(2, '0');

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'THE JOURNEY OF A CHAMPION',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Brand.coralRed,
                  fontSize: 11,
                  letterSpacing: 3,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              '$current / $total',
              style: const TextStyle(color: Brand.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: Brand.white,
        backgroundColor: Brand.darkMaroon,
        side: const BorderSide(color: Brand.coralRed),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        textStyle: const TextStyle(fontSize: 12, letterSpacing: 1),
      ),
      child: Text(label),
    );
  }
}
