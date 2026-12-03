import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

class LevelUpStepList extends StatelessWidget {
  const LevelUpStepList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: children);
  }
}

class LevelUpHeading extends StatelessWidget {
  const LevelUpHeading(this.title, {super.key, this.subtitle, this.trailing, this.warning});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final String? warning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.headlineSmall),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodyMedium?.copyWith(color: context.tokens.boneMuted),
                  ),
                ],
                if (warning != null && warning!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    warning!,
                    key: const Key('levelup-choice-warning'),
                    style: theme.textTheme.bodySmall?.copyWith(color: context.tokens.blood),
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
