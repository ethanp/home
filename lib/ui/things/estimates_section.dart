import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_dao.dart';
import '../../data/home_providers.dart';
import '../../model/estimate.dart';
import '../../model/home_record.dart';
import '../../model/household.dart';
import '../../model/day_wording.dart';
import '../../model/log_entry.dart';
import '../../model/thing.dart';
import '../../model/todo.dart';
import '../forms/estimate_form.dart';
import '../shared/home_place.dart';
import '../shared/home_section.dart';

/// The fixes on offer for a thing side by side, what each would cost in
/// money, time and years, and the choice between them. Hidden for a thing in
/// good shape that never had one.
class const EstimatesSection({
  super.key,
  required final Thing thing,
  required final Household household,
}) extends ConsumerWidget {
  static const _maxSideBySide = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Estimate> estimates = household.estimatesOf(thing.id);
    if (estimates.isEmpty && !thing.condition.needsDecision) {
      return const SizedBox.shrink();
    }
    return HomeSection(
      title: 'Estimates',
      actionLabel: 'Add',
      onAction: () => HomeNavigation.openForm<void>(
        context,
        EstimateForm(thingId: thing.id),
      ),
      children: [
        if (thing.expectedUse != null)
          Padding(
            padding: const EdgeInsets.only(bottom: ELayout.spaceSm),
            child: Text(
              'How much use it gets: ${thing.expectedUse}',
              style: EText.body.small,
            ),
          ),
        if (estimates.isEmpty) const SectionHint('No estimates yet.'),
        for (var index = 0; index < estimates.length; index += _maxSideBySide)
          _sideBySide(
            context,
            estimates.skip(index).take(_maxSideBySide).toList(),
          ),
        if (thing.condition.needsDecision) _decision(context, ref, estimates),
      ],
    );
  }

  Widget _sideBySide(BuildContext context, List<Estimate> pair) => Padding(
    padding: const EdgeInsets.only(bottom: ELayout.spaceSm),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ELayout.spaceSm,
        children: [
          for (final estimate in pair)
            Expanded(child: _estimateCard(context, estimate)),
        ],
      ),
    ),
  );

  Widget _estimateCard(BuildContext context, Estimate estimate) => ESurface(
    kind: ESurfaceKind.inset,
    padding: const EdgeInsets.all(ELayout.spaceMd),
    onActivated: () => HomeNavigation.openForm<void>(
      context,
      EstimateForm(thingId: thing.id, estimate: estimate),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (estimate.isChosen) ...[
          const EStatusChip(label: 'Picked', tone: EStatusTone.success),
          ELayout.vSpace.xs,
        ],
        Text(
          estimate.amountCents == null
              ? 'No amount yet'
              : estimate.amountCents! % 100 == 0
              ? formatCents(estimate.amountCents!).replaceFirst('.00', '')
              : formatCents(estimate.amountCents!),
          style: estimate.amountCents == null
              ? EText.body.small.muted
              : EText.headline.small,
        ),
        Text(estimate.title, style: EText.body.small),
        ELayout.vSpace.xs,
        for (final consequence in estimate.consequences)
          Text(consequence, style: EText.label.small.tertiary),
        Text(
          [
            ?household.businessById(estimate.businessId)?.name,
            ?estimate.receivedOn?.caption,
          ].join(', '),
          style: EText.label.small.muted,
        ),
      ],
    ),
  );

  Widget _decision(
    BuildContext context,
    WidgetRef ref,
    List<Estimate> estimates,
  ) => Row(
    spacing: ELayout.spaceSm,
    children: [
      Expanded(
        child: OutlinedButton(
          onPressed: thing.isBacklogged ? null : () => _keepWaiting(ref),
          child: Text(thing.isBacklogged ? 'In the backlog' : 'Keep waiting'),
        ),
      ),
      if (estimates.isNotEmpty)
        Expanded(
          child: FilledButton(
            onPressed: () => _pickFix(context, ref, estimates),
            child: const Text('Pick a fix'),
          ),
        ),
    ],
  );

  Future<void> _keepWaiting(WidgetRef ref) async {
    final CalendarDay today = ref.read(todayProvider);
    final HomeDao dao = await ref.read(homeDaoProvider.future);
    await dao.save([
      thing.withDecision(condition: thing.condition, isBacklogged: true),
      _logged('Moved to backlog', today),
    ]);
  }

  /// Picking a fix takes the thing out of the backlog and leaves a todo to
  /// get it done.
  Future<void> _pickFix(
    BuildContext context,
    WidgetRef ref,
    List<Estimate> estimates,
  ) async {
    final CalendarDay today = ref.read(todayProvider);
    final Future<HomeDao> openingDao = ref.read(homeDaoProvider.future);
    final Estimate? picked = await showDialog<Estimate>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Which fix?'),
        children: [
          for (final estimate in estimates)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(estimate),
              child: Text(
                [
                  estimate.title,
                  if (estimate.amountCents != null)
                    formatCents(estimate.amountCents!),
                ].join(', '),
                style: EText.body.medium,
              ),
            ),
        ],
      ),
    );
    if (picked == null) return;
    await (await openingDao).save([
      thing.withDecision(condition: thing.condition, isBacklogged: false),
      for (final estimate in estimates)
        if (estimate.isChosen != (estimate.id == picked.id))
          estimate.withChosen(isChosen: estimate.id == picked.id),
      Todo(
        id: HomeRecord.newId(),
        thingId: thing.id,
        title: 'Get it fixed: ${picked.title}',
      ),
      _logged('Picked a fix: ${picked.title}', today),
    ]);
  }

  LogEntry _logged(String title, CalendarDay today) => LogEntry(
    id: HomeRecord.newId(),
    thingId: thing.id,
    title: title,
    happenedOn: today,
  );
}
