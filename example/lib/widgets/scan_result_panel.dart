import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lens24f_example/theme/demo_theme.dart';
import 'package:lens24f_example/widgets/animated_card_preview.dart';
import 'package:lens24f_example/widgets/demo_lottie_card.dart';

class ScanResultPanel extends StatelessWidget {
  const ScanResultPanel({
    super.key,
    required this.headline,
    required this.detail,
    required this.cardImageBytes,
  });

  final String? headline;
  final String? detail;
  final Uint8List? cardImageBytes;

  @override
  Widget build(BuildContext context) {
    final resultKey = ValueKey<String>(
      '${headline ?? 'empty'}|${cardImageBytes?.lengthInBytes ?? 0}',
    );

    return AnimatedSwitcher(
      duration: motionDuration,
      switchInCurve: motionCurve,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      layoutBuilder: (currentChild, previousChildren) {
        return currentChild ?? const SizedBox.shrink();
      },
      child: KeyedSubtree(
        key: resultKey,
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (headline == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const DemoLottieCard(size: 184, zoom: 1.26),
          const SizedBox(height: 6),
          Text(
            'Scan result',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Tap “Scan a card” to run const Lens24f().scan() and see output here.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          headline!,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: 8),
          Text(detail!, style: theme.textTheme.bodyMedium),
        ],
        if (cardImageBytes != null) ...[
          const SizedBox(height: 16),
          const Text('Scanned card image'),
          const SizedBox(height: 8),
          AnimatedCardPreview(bytes: cardImageBytes!),
        ],
      ],
    );
  }
}
