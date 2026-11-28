import 'package:flutter/material.dart';

class BulletLine extends StatelessWidget {
  const BulletLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bodyStyle = theme.textTheme.bodyMedium!;
    final fontSize = bodyStyle.fontSize ?? 14;
    final lineHeight = fontSize * (bodyStyle.height ?? 1.43);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 16,
            child: Padding(
              padding: EdgeInsets.only(top: (lineHeight - fontSize) / 2),
              child: Text(
                '•',
                style: bodyStyle.copyWith(
                  color: theme.colorScheme.primary,
                  height: 1,
                ),
              ),
            ),
          ),
          Expanded(child: Text(text, style: bodyStyle)),
        ],
      ),
    );
  }
}
