import 'package:flutter/material.dart';
import 'package:lens24f_example/widgets/expandable_tile.dart';

class LicenseSection extends StatelessWidget {
  const LicenseSection({
    super.key,
    required this.expanded,
    required this.onExpandedChanged,
    required this.usingLicenseKey,
    required this.bootstrapping,
    required this.initError,
  });

  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;
  final bool usingLicenseKey;
  final bool bootstrapping;
  final String? initError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (initError != null) {
      return ExpandableTile(
        leadingIcon: Icons.key_off_outlined,
        title: 'License',
        subtitle: 'Init failed',
        expanded: expanded,
        onExpandedChanged: onExpandedChanged,
        children: [
          Text(
            initError!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      );
    }

    final modeLabel = bootstrapping
        ? 'Checking…'
        : usingLicenseKey
        ? 'Licensed (LENS24_LICENSE)'
        : 'Evaluation (no license key)';

    final modeDetail = usingLicenseKey
        ? 'Production key from --dart-define=LENS24_LICENSE=….'
        : 'Trial with watermark. Purchase a key for production — see the '
              'plugin README.';

    return ExpandableTile(
      leadingIcon: Icons.verified_user_outlined,
      title: 'License',
      subtitle: modeLabel,
      expanded: expanded,
      onExpandedChanged: onExpandedChanged,
      children: [
        Text(
          modeDetail,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
