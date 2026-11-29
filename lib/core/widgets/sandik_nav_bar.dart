import 'package:material_ui/material_ui.dart';

import '../theme/ceyiz_palette.dart';

class SandikNavDestination {
  const SandikNavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Bottom navigation on a linen strip; the chosen tab gets a brass dot.
class SandikNavBar extends StatelessWidget {
  const SandikNavBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<SandikNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = CeyizPalette.of(context);
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.card,
        border: Border(top: BorderSide(color: p.line)),
        boxShadow: [
          BoxShadow(
            color: p.headerTop.withValues(alpha: .06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (final (index, d) in destinations.indexed)
                Expanded(
                  child: Semantics(
                    selected: index == selectedIndex,
                    button: true,
                    child: InkResponse(
                      onTap: () => onSelected(index),
                      radius: 40,
                      child: _NavItem(
                        destination: d,
                        selected: index == selectedIndex,
                        palette: p,
                        labelStyle: theme.textTheme.labelSmall!,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.palette,
    required this.labelStyle,
  });

  final SandikNavDestination destination;
  final bool selected;
  final CeyizPalette palette;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final color = selected ? palette.accent : palette.inkSoft;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          width: selected ? 18 : 0,
          height: 3,
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: palette.brass,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Icon(
          selected ? destination.selectedIcon : destination.icon,
          color: color,
          size: 24,
        ),
        const SizedBox(height: 3),
        Text(
          destination.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: labelStyle.copyWith(
            color: color,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            letterSpacing: .2,
          ),
        ),
      ],
    );
  }
}
