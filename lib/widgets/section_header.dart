import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    if (trailing == null) {
      return Text(title, style: Theme.of(context).textTheme.titleLarge);
    }

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final compact = MediaQuery.sizeOf(context).width < 360 || textScale >= 1.35;

    if (compact) {
      return Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          trailing!,
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        trailing!,
      ],
    );
  }
}
