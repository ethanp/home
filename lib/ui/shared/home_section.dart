import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A titled section of a page, with an optional small text button in its top
/// line.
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
    child: EPanel(
      title: title,
      status: actionLabel == null ? null : _action(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  Widget _action() => TextButton(
    onPressed: onAction,
    style: TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: ELayout.spaceXs),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      foregroundColor: EColors.accentGlow,
      textStyle: EText.label.medium,
    ),
    child: Text(actionLabel!),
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
