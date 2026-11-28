import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lens24f_example/theme/demo_theme.dart';

class AnimatedCardPreview extends StatefulWidget {
  const AnimatedCardPreview({super.key, required this.bytes});

  final Uint8List bytes;

  @override
  State<AnimatedCardPreview> createState() => _AnimatedCardPreviewState();
}

class _AnimatedCardPreviewState extends State<AnimatedCardPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: motionDuration,
    );
    _fade = CurvedAnimation(parent: _controller, curve: motionCurve);
    _scale = Tween<double>(begin: 0.94, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: motionCurve),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: AspectRatio(
              aspectRatio: 1.586,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  widget.bytes,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
