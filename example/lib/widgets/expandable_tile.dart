import 'package:flutter/material.dart';
import 'package:lens24f_example/theme/demo_theme.dart';

/// Matches [ListTile] title inset (content padding + leading + gap).
const kExpandedContentStart = 72.0;

class ExpandableTile extends StatelessWidget {
  const ExpandableTile({
    super.key,
    required this.leadingIcon,
    required this.title,
    required this.subtitle,
    required this.expanded,
    required this.onExpandedChanged,
    required this.children,
  });

  final IconData leadingIcon;
  final String title;
  final String subtitle;
  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: Icon(leadingIcon, color: colorScheme.primary),
          title: Text(title),
          subtitle: Text(
            subtitle,
            maxLines: expanded ? null : 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: AnimatedRotation(
            turns: expanded ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            child: Icon(Icons.expand_more, color: colorScheme.onSurfaceVariant),
          ),
          onTap: () => onExpandedChanged(!expanded),
        ),
        AnimatedSize(
          duration: motionDuration,
          curve: motionCurve,
          alignment: Alignment.topCenter,
          child: expanded
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(
                    kExpandedContentStart,
                    0,
                    16,
                    16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
