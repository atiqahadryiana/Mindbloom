import 'package:flutter/material.dart';
import 'help_now.dart';

class MindBloomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MindBloomAppBar({
    super.key,
    required this.title,
    this.showLogo = false,
    this.actions,
  });

  final String title;
  final bool showLogo;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showLogo) ...[
            Icon(Icons.local_florist_rounded, size: 22, color: scheme.primary),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        if (actions != null) ...actions!,
        const HelpNowButton(),
      ],
    );
  }
}
