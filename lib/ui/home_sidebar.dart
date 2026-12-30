import 'package:ethan_sync/ethan_sync.dart';
import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../app_identity.dart';
import '../model/household.dart';
import '../model/thing.dart';
import 'forms/thing_form.dart';
import 'search/search_page.dart';
import 'shared/compose_bar.dart';
import 'shared/home_place.dart';
import 'shared/home_section.dart';
import 'shared/thing_condition_tone.dart';

/// The things in their two groups, then the way to businesses.
class const HomeSidebar({
  super.key,
  required final Household household,
  required final CalendarDay today,
  required final HomePlace place,

  /// True when the timeline has no pane of its own.
  required final bool offersTimeline,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _header(context),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: ELayout.spaceSm),
          children: [
            if (household.things.isEmpty)
              const SectionHint('Add a thing you look after to start.'),
            ..._group(
              context,
              'Needs a decision',
              household.thingsNeedingDecision,
            ),
            ..._group(context, 'In good shape', household.thingsInGoodShape),
            ELayout.vSpace.md,
            if (offersTimeline)
              _row(
                context,
                icon: Icons.timeline,
                title: 'Timeline',
                detail: '${household.datedTodos.length} coming up',
                destination: const TimelinePlace(),
                isSelected: place is TimelinePlace,
              ),
            _row(
              context,
              icon: Icons.storefront_outlined,
              title: 'Businesses',
              detail: '${household.businesses.length} saved',
              destination: const BusinessesPlace(),
              isSelected: place is BusinessesPlace || place is BusinessPlace,
            ),
          ],
        ),
      ),
      const ComposeBar(),
    ],
  );

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      ELayout.spaceLg,
      ELayout.spaceMd,
      ELayout.spaceXs,
      ELayout.spaceSm,
    ),
    child: Row(
      children: [
        Expanded(child: Text(AppIdentity.displayName, style: EText.title)),
        const ESyncPhaseIcon(),
        IconButton(
          tooltip: 'Search',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.search),
          onPressed: () =>
              HomeNavigation.openForm<void>(context, const SearchPage()),
        ),
        IconButton(
          tooltip: 'New thing',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.add),
          onPressed: () => ThingForm.addAndShow(context),
        ),
      ],
    ),
  );

  List<Widget> _group(
    BuildContext context,
    String title,
    List<Thing> things,
  ) => [
    if (things.isNotEmpty)
      Padding(
        padding: const EdgeInsets.fromLTRB(
          ELayout.spaceSm,
          ELayout.spaceMd,
          ELayout.spaceSm,
          ELayout.spaceXs,
        ),
        child: Text(title, style: EText.label.small.muted),
      ),
    for (final thing in things)
      _row(
        context,
        icon: thing.icon.glyph,
        title: thing.name,
        detail: household.summaryOf(thing, today),
        condition: thing.condition,
        destination: ThingPlace(thing.id),
        isSelected: switch (place) {
          ThingPlace(:final thingId) => thingId == thing.id,
          _ => false,
        },
      ),
  ];

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String detail,
    required HomePlace destination,
    required bool isSelected,
    ThingCondition condition = ThingCondition.good,
  }) => Material(
    color: isSelected
        ? EColors.accent.withValues(alpha: 0.22)
        : Colors.transparent,
    borderRadius: ELayout.borderRadiusSm,
    child: InkWell(
      borderRadius: ELayout.borderRadiusSm,
      onTap: () => HomeNavigation.show(context, destination),
      child: Padding(
        padding: const EdgeInsets.all(ELayout.spaceSm),
        child: Row(
          children: [
            Icon(icon, size: 22, color: EColors.accentGlow),
            ELayout.hSpace.sm,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: EText.label.medium),
                  Text(
                    detail,
                    style: EText.label.small.muted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (condition.needsDecision)
              EStatusChip(
                label: condition.nameAsCapitalizedWords,
                tone: condition.tone,
              ),
          ],
        ),
      ),
    ),
  );
}
