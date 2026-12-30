import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../forms/quick_entry_form.dart';
import 'home_place.dart';

/// Looks like a message field; opens quick entry. On a thing's page what is
/// typed belongs to that thing.
class const ComposeBar({
  super.key,
  final String hint = 'What happened?',
  final String? thingId,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      ELayout.spaceLg,
      ELayout.spaceSm,
      ELayout.spaceLg,
      ELayout.spaceSm,
    ),
    child: ESurface(
      kind: ESurfaceKind.inset,
      onActivated: () => HomeNavigation.openForm<void>(
        context,
        QuickEntryForm(withinThingId: thingId),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: ELayout.spaceLg,
        vertical: ELayout.spaceMd,
      ),
      child: Row(
        children: [
          Expanded(child: Text(hint, style: EText.body.medium.muted)),
          Icon(
            Icons.edit_outlined,
            size: ELayout.typeSize(16),
            color: EColors.accentGlow,
          ),
        ],
      ),
    ),
  );
}

/// A page that scrolls behind nothing: its compose bar stays in view under
/// it, clear of the tab bar.
class const PageOverComposeBar({
  super.key,
  required final Widget page,
  final ComposeBar composeBar = const ComposeBar(),
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Expanded(child: page), composeBar],
    ),
  );
}
