import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/household.dart';
import '../../model/day_wording.dart';
import '../../model/thing.dart';
import '../../model/todo.dart';
import '../shared/countdown_ring.dart';
import '../shared/home_place.dart';
import '../shared/thing_condition_tone.dart';

/// Things two to a row, each row as tall as its taller tile.
class const ThingTileGrid({
  super.key,
  required final List<Thing> things,
  required final Household household,
  required final CalendarDay today,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var index = 0; index < things.length; index += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: ELayout.spaceSm),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _tile(things[index])),
                ELayout.hSpace.sm,
                Expanded(
                  child: index + 1 < things.length
                      ? _tile(things[index + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
    ],
  );

  Widget _tile(Thing thing) =>
      ThingTile(thing: thing, household: household, today: today);
}

class const ThingTile({
  super.key,
  required final Thing thing,
  required final Household household,
  required final CalendarDay today,
}) extends StatelessWidget {
  static const _maxRings = 4;

  @override
  Widget build(BuildContext context) {
    final List<Todo> repeating = household.repeatingTodosOf(thing.id);
    return ECard(
      kind: ESurfaceKind.row,
      padding: const EdgeInsets.all(ELayout.spaceMd),
      onActivated: () => HomeNavigation.show(context, ThingPlace(thing.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconAndCondition(),
          ELayout.vSpace.sm,
          Text(thing.name, style: EText.cardTitle),
          ELayout.vSpace.xs,
          Text(
            household.summaryOf(thing, today),
            style: EText.label.small.tertiary,
          ),
          if (repeating.length > 1) ...[
            ELayout.vSpace.sm,
            _miniRings(repeating),
          ],
        ],
      ),
    );
  }

  Widget _iconAndCondition() => Row(
    children: [
      Icon(
        thing.icon.glyph,
        size: ELayout.typeSize(20),
        color: EColors.accentGlow,
      ),
      const Spacer(),
      if (thing.condition.needsDecision)
        EStatusChip(
          label: thing.condition.nameAsCapitalizedWords,
          tone: thing.condition.tone,
        ),
    ],
  );

  Widget _miniRings(List<Todo> repeating) => Row(
    spacing: ELayout.spaceSm,
    children: [
      for (final todo in repeating.take(_maxRings))
        Tooltip(
          message: '${todo.shortName}, ${todo.dueOn!.countdownFrom(today)}',
          child: CountdownRing(
            todo: todo,
            today: today,
            diameter: 24,
            showsDays: false,
          ),
        ),
    ],
  );
}
