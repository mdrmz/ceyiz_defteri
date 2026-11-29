import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'sandik_nav_bar.dart';
import 'sandik_nav_icons.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SandikNavBar(
        selectedIndex: navigationShell.currentIndex,
        onSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          SandikNavDestination(glyph: NavGlyph.chest, label: l10n.navItems),
          SandikNavDestination(
            glyph: NavGlyph.rooms,
            label: l10n.navCategories,
          ),
          SandikNavDestination(glyph: NavGlyph.pouch, label: l10n.navBudget),
          SandikNavDestination(glyph: NavGlyph.rings, label: l10n.navSharing),
        ],
      ),
    );
  }
}
