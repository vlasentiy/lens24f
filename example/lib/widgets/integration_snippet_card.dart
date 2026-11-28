import 'package:flutter/material.dart';

/// Highlights the two API calls integrators need — matches [DemoHomePage].
class IntegrationSnippetCard extends StatelessWidget {
  const IntegrationSnippetCard({super.key});

  static const _snippet = '''
await Lens24f.init(license: license);
// …
final result = await const Lens24f().scan();''';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Integration',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              _snippet,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                height: 1.45,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'This demo uses exactly that in demo_home_page.dart.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
