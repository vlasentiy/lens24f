import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Intro-style card scan animation bundled with the example app.
class DemoLottieCard extends StatefulWidget {
  const DemoLottieCard({
    super.key,
    this.size = 168,
    this.zoom = 1.22,
  });

  final double size;

  /// Scales artwork past the layout box to trim empty Lottie composition margins.
  final double zoom;

  @override
  State<DemoLottieCard> createState() => _DemoLottieCardState();
}

class _DemoLottieCardState extends State<DemoLottieCard>
    with SingleTickerProviderStateMixin {
  static const _asset = 'assets/lens24_animation.zip';

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _play() {
    _controller
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Card scanning animation',
      button: true,
      child: GestureDetector(
        onTap: _play,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: ClipRect(
            child: Transform.scale(
              scale: widget.zoom,
              child: Lottie.asset(
                _asset,
                controller: _controller,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                repeat: false,
                onLoaded: (composition) {
                  _controller.duration = composition.duration;
                  _controller.forward();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
