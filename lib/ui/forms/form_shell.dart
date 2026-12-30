import 'package:ethan_ui/ethan_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_dao.dart';
import '../../data/home_providers.dart';
import '../../model/home_record.dart';

/// The look every form shares: title, fields that scroll, and one Save.
class const FormShell({
  super.key,
  required final String title,
  required final List<Widget> children,

  /// Null while something required is missing.
  required final VoidCallback? onSave,
  final String saveLabel = 'Save',
  final VoidCallback? onDelete,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => EScaffoldShell(
    contentMaxWidth: ELayout.feedContentMaxWidth,
    appBar: EAppHeader(
      title: title,
      automaticallyImplyLeading: false,
      leading: IconButton(
        tooltip: 'Close',
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        if (onDelete != null)
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context),
          ),
      ],
    ),
    bottomBar: EFrostedFill(
      edge: EFrostEdge.bottom,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            ELayout.spaceLg,
            ELayout.spaceMd,
            ELayout.spaceLg,
            ELayout.spaceMd + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: FilledButton(onPressed: onSave, child: Text(saveLabel)),
        ),
      ),
    ),
    body: EPageList(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: children,
    ),
  );

  Future<void> _confirmDelete(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this?'),
        content: const Text('It goes away on every device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) onDelete!();
  }
}

/// A form over the household: writes through the DAO, then closes.
abstract class HomeFormState<FormWidget extends ConsumerStatefulWidget>()
    extends ConsumerState<FormWidget> {
  bool isSaving = false;

  final List<TextEditingController> _textControllers = [];

  /// A controller this form disposes. Typing rebuilds it, so Save can follow
  /// what is filled in.
  TextEditingController textController([String? initialText]) {
    final controller = TextEditingController(text: initialText)
      ..addListener(() => setState(() {}));
    _textControllers.add(controller);
    return controller;
  }

  @override
  void dispose() {
    for (final controller in _textControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Runs [write] and closes the form with [result]. A failed write keeps it
  /// open with what was typed.
  Future<void> writeAndClose(
    Future<void> Function(HomeDao dao) write, {
    Object? result,
  }) async {
    final Future<HomeDao> openingDao = ref.read(homeDaoProvider.future);
    setState(() => isSaving = true);
    try {
      await write(await openingDao);
      if (mounted) Navigator.of(context).pop(result);
    } catch (error, stackTrace) {
      errorBus.add(AppError('Save', error, stackTrace));
      if (mounted) setState(() => isSaving = false);
    }
  }

  void delete(HomeRecord record) => writeAndClose((dao) => dao.remove(record));

  /// [save] while the form is [complete] and not already saving.
  VoidCallback? saveWhen(bool complete, VoidCallback save) =>
      complete && !isSaving ? save : null;
}

extension FilledText on TextEditingController {
  /// Null when nothing but spaces was typed.
  String? get filledText {
    final String trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// The number typed, ignoring `$` and thousands commas; null when there is
  /// none or it is not a number of 0 or more.
  double? get filledNumber {
    final double? number = double.tryParse(
      text.replaceAll(RegExp(r'[$,\s]'), ''),
    );
    return number != null && number >= 0 ? number : null;
  }

  int? get filledCents =>
      filledNumber == null ? null : (filledNumber! * 100).round();

  /// Something is typed that is no number, so saving would lose it.
  bool get holdsBadNumber => filledText != null && filledNumber == null;
}
