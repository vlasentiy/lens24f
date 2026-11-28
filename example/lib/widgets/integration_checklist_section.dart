import 'package:flutter/material.dart';
import 'package:lens24f_example/widgets/bullet_line.dart';
import 'package:lens24f_example/widgets/expandable_tile.dart';

class IntegrationChecklistSection extends StatelessWidget {
  const IntegrationChecklistSection({
    super.key,
    required this.expanded,
    required this.onExpandedChanged,
  });

  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;

  static const _tips = [
    'See demo/demo_home_page.dart — Lens24f.init then const Lens24f().scan().',
    'Optional: example_lens24.dart for scan options and result formatting.',
    'Call Lens24f.init once before Lens24f.scan.',
    'iOS: physical device; run pod install after pub get.',
    'Android: applicationId must match your license when licensed.',
  ];

  @override
  Widget build(BuildContext context) {
    return ExpandableTile(
      leadingIcon: Icons.checklist_rounded,
      title: 'Integration checklist',
      subtitle: '${_tips.length} steps',
      expanded: expanded,
      onExpandedChanged: onExpandedChanged,
      children: [
        for (final tip in _tips) BulletLine(text: tip),
      ],
    );
  }
}
