import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/household.dart';
import '../../model/day_wording.dart';
import '../../model/timeline_event.dart';
import '../forms/estimate_form.dart';
import '../forms/log_entry_form.dart';
import 'home_place.dart';

/// Something that happened: title, where and who, day and cost. Tapping it
/// opens the record to change.
class const EventRow({
  super.key,
  required final TimelineEvent event,
  required final Household household,
  final bool showsThing = true,
  final bool showsBusiness = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => HomeNavigation.openForm<void>(context, switch (event) {
      LoggedEvent(:final entry) => LogEntryForm(entry: entry),
      EstimateReceived(:final estimate) => EstimateForm(
        thingId: estimate.thingId,
        estimate: estimate,
      ),
    }),
    borderRadius: ELayout.borderRadiusSm,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _titleAndDetail()),
          ELayout.hSpace.sm,
          _dayAndCost(),
        ],
      ),
    ),
  );

  Widget _titleAndDetail() {
    final String detail = [
      if (showsThing) ?household.thingById(event.thingId)?.name,
      if (showsBusiness) ?household.businessById(event.businessId)?.name,
    ].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(event.title, style: EText.label.medium),
        if (detail.isNotEmpty) Text(detail, style: EText.label.small.muted),
        if (event.note != null) Text(event.note!, style: EText.caption),
      ],
    );
  }

  Widget _dayAndCost() => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(event.day.caption, style: EText.label.medium.tertiary),
      if (event.costCents != null)
        Text(formatCents(event.costCents!), style: EText.label.small.muted),
    ],
  );
}
