import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A titled card on a page, with an optional small text button at its right.
class const HomeSection({
  super.key,
  required final String title,
  required final List<Widget> children,
  final String? actionLabel,
  final VoidCallback? onAction,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ELayout.spaceMd),
    child: ECard(
      padding: const EdgeInsets.fromLTRB(
        ELayout.spaceLg,
        ELayout.spaceMd,
        ELayout.spaceLg,
        ELayout.spaceMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_header(), ELayout.vSpace.xs, ...children],
      ),
    ),
  );

  Widget _header() => Row(
    children: [
      Expanded(child: Text(title, style: EText.sectionTitle)),
      if (actionLabel != null)
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            foregroundColor: EColors.accentGlow,
            textStyle: EText.label.medium,
          ),
          child: Text(actionLabel!),
        ),
    ],
  );
}

/// What a section says while it has nothing to list.
class const SectionHint(final String text) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: ELayout.spaceXs),
    child: Text(text, style: EText.body.small.muted),
  );
}
