import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'businesses/businesses_page.dart';
import 'home_panes.dart';
import 'things/things_page.dart';
import 'timeline/timeline_page.dart';

/// Tabs on a phone, panes side by side in a window with room for them.
class const HomeShell() extends StatelessWidget {
  @override
  Widget build(BuildContext context) => EWidthClass.of(context).isCompact
      ? const EMainTabScreen(
          tabs: [
            EMainTab(
              icon: Icons.home_outlined,
              label: 'Things',
              screen: ThingsPage(),
            ),
            EMainTab(
              icon: Icons.timeline,
              label: 'Timeline',
              screen: TimelinePage(),
            ),
            EMainTab(
              icon: Icons.storefront_outlined,
              label: 'Businesses',
              screen: BusinessesPage(),
            ),
          ],
        )
      : const HomePanes();
}
