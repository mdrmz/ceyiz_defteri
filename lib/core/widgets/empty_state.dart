import 'package:material_ui/material_ui.dart';

import '../theme/ceyiz_palette.dart';
import 'ornaments.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.title,
    this.action,
    this.showChest = false,
  });

  final IconData icon;
  final String message;

  /// Optional serif headline above the message.
  final String? title;

  /// Optional button shown under the message.
  final Widget? action;

  /// Shows the trousseau chest instead of [icon].
  final bool showChest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = CeyizPalette.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 132,
                child: CustomPaint(
                  painter: StitchBorderPainter(
                    color: p.brass.withValues(alpha: .7),
                    radius: 66,
                    inset: 2,
                    strokeWidth: 1.6,
                    dash: 5,
                    gap: 5,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.card,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: showChest
                            ? const SandikMark(size: 64)
                            : Icon(icon, size: 44, color: p.accent),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (title != null) ...[
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: p.accent,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: p.inkSoft,
                  height: 1.45,
                ),
              ),
              if (action case final action?) ...[
                const SizedBox(height: 20),
                action,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
