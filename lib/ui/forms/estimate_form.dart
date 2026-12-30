import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_providers.dart';
import '../../model/estimate.dart';
import '../../model/home_record.dart';
import 'form_fields.dart';
import 'form_shell.dart';
import 'record_pickers.dart';

/// Adds an estimate for a thing, or edits [estimate].
class const EstimateForm({
  super.key,
  required final String thingId,
  final Estimate? estimate,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<EstimateForm> createState() => _EstimateFormState();
}

class _EstimateFormState() extends HomeFormState<EstimateForm> {
  late final CalendarDay _today = ref.read(todayProvider);
  late final TextEditingController _title = textController(
    widget.estimate?.title,
  );
  late final TextEditingController _amount = textController(
    widget.estimate?.amountCents == null
        ? null
        : (widget.estimate!.amountCents! / 100).toStringAsFixed(2),
  );
  late final TextEditingController _retirementDelay = textController(
    _numberText(widget.estimate?.retirementDelayMonths),
  );
  late final TextEditingController _expectedLife = textController(
    _numberText(widget.estimate?.expectedLifeYears),
  );
  late final TextEditingController _note = textController(
    widget.estimate?.note,
  );
  late String? _businessId = widget.estimate?.businessId;
  late CalendarDay? _receivedOn = widget.estimate == null
      ? _today
      : widget.estimate!.receivedOn;

  static String? _numberText(double? number) =>
      number?.toString().replaceFirst(RegExp(r'\.0$'), '');

  bool get _isComplete =>
      _title.filledText != null &&
      ![
        _amount,
        _retirementDelay,
        _expectedLife,
      ].any((field) => field.holdsBadNumber);

  @override
  Widget build(BuildContext context) => FormShell(
    title: widget.estimate == null ? 'New estimate' : 'Edit estimate',
    onDelete: widget.estimate == null ? null : () => delete(widget.estimate!),
    onSave: saveWhen(_isComplete, _save),
    children: [
      LabeledField(
        label: 'What it repairs',
        child: ETextField(controller: _title),
      ),
      LabeledField(
        label: 'Amount',
        isOptional: true,
        child: MoneyField(controller: _amount),
      ),
      LabeledField(
        label: 'Company',
        child: BusinessPicker(
          businessId: _businessId,
          noneLabel: 'Not saved',
          onChanged: (id) => setState(() => _businessId = id),
        ),
      ),
      Row(
        spacing: ELayout.spaceMd,
        children: [
          Expanded(child: _numberField('Months later retirement', _retirementDelay)),
          Expanded(child: _numberField('Years it should last', _expectedLife)),
        ],
      ),
      LabeledField(
        label: 'Received',
        child: DayField(
          day: _receivedOn,
          today: _today,
          onChanged: (day) => setState(() => _receivedOn = day),
        ),
      ),
      LabeledField(
        label: 'Note',
        isOptional: true,
        child: ETextField(controller: _note, maxLines: null),
      ),
    ],
  );

  Widget _numberField(String label, TextEditingController controller) =>
      LabeledField(
        label: label,
        child: ETextField(
          controller: controller,
          hintText: 'Not known',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
      );

  void _save() {
    final estimate = Estimate(
      id: widget.estimate?.id ?? HomeRecord.newId(),
      thingId: widget.thingId,
      businessId: _businessId,
      title: _title.filledText!,
      amountCents: _amount.filledCents,
      retirementDelayMonths: _retirementDelay.filledNumber,
      expectedLifeYears: _expectedLife.filledNumber,
      receivedOn: _receivedOn,
      note: _note.filledText,
      isChosen: widget.estimate?.isChosen ?? false,
    );
    writeAndClose((dao) => dao.save([estimate]));
  }
}
