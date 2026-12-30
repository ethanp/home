import 'package:ethan_sync/ethan_sync.dart';
import 'package:ethan_ui/ethan_ui.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../model/business.dart';
import '../model/household.dart';
import '../model/thing.dart';
import 'businesses/business_detail.dart';
import 'businesses/businesses_list.dart';
import 'forms/business_form.dart';
import 'forms/thing_form.dart';
import 'forms/todo_form.dart';
import 'home_sidebar.dart';
import 'shared/compose_bar.dart';
import 'shared/home_place.dart';
import 'shared/household_builder.dart';
import 'things/thing_detail.dart';
import 'timeline/timeline_list.dart';

/// The Mac window: every thing at the left, the chosen one in the middle, and
/// the timeline at the right when there is room for it.
class const HomePanes() extends StatefulWidget {
  @override
  State<HomePanes> createState() => _HomePanesState();
}

class _HomePanesState() extends State<HomePanes> {
  static const _sidebarWidth = 280.0;
  static const _timelineWidth = 400.0;

  /// Null until something is chosen: the first thing in the sidebar shows.
  HomePlace? _place;

  @override
  Widget build(BuildContext context) {
    final bool hasTimelinePane = EWidthClass.of(context) == EWidthClass.wide;
    return HomeNavigation(
      onShow: (place) => setState(() => _place = place),
      child: EScaffoldShell(
        contentMaxWidth: double.infinity,
        body: HouseholdBuilder(
          builder: (context, household, today) {
            final HomePlace place = _shownPlace(household, hasTimelinePane);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _sidebarWidth,
                  child: HomeSidebar(
                    household: household,
                    today: today,
                    place: place,
                    offersTimeline: !hasTimelinePane,
                  ),
                ),
                const VerticalDivider(width: 1, color: EColors.border),
                Expanded(
                  child: _middlePane(
                    context,
                    place,
                    household,
                    today,
                    isRightmost: !hasTimelinePane,
                  ),
                ),
                if (hasTimelinePane) ...[
                  const VerticalDivider(width: 1, color: EColors.border),
                  SizedBox(
                    width: _timelineWidth,
                    child: _timelinePane(context, household, today),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  HomePlace _shownPlace(Household household, bool hasTimelinePane) {
    final HomePlace? place = _place;
    final bool isGone = switch (place) {
      null => true,
      ThingPlace(:final thingId) => household.thingById(thingId) == null,
      BusinessPlace(:final businessId) =>
        household.businessById(businessId) == null,
      BusinessesPlace() => false,
      TimelinePlace() => hasTimelinePane,
    };
    if (!isGone) return place!;
    final Thing? firstThing = [
      ...household.thingsNeedingDecision,
      ...household.thingsInGoodShape,
    ].firstOrNull;
    return firstThing == null
        ? const BusinessesPlace()
        : ThingPlace(firstThing.id);
  }

  Widget _middlePane(
    BuildContext context,
    HomePlace place,
    Household household,
    CalendarDay today, {
    required bool isRightmost,
  }) {
    switch (place) {
      case ThingPlace(:final thingId):
        final Thing thing = household.thingById(thingId)!;
        return _Pane(
          title: thing.name,
          action: _PaneAction(
            'Edit',
            Icons.edit_outlined,
            ThingForm(thing: thing),
          ),
          footer: ComposeBar(
            hint: 'Add to ${thing.name.toLowerCase()}',
            thingId: thing.id,
          ),
          holdsFeedbackButton: isRightmost,
          child: _scrolling(
            ThingDetail(thing: thing, household: household, today: today),
            key: ValueKey(thing.id),
          ),
        );
      case BusinessPlace(:final businessId):
        final Business business = household.businessById(businessId)!;
        return _Pane(
          title: business.name,
          action: _PaneAction(
            'Edit',
            Icons.edit_outlined,
            BusinessForm(business: business),
          ),
          holdsFeedbackButton: isRightmost,
          child: _scrolling(
            BusinessDetail(business: business, household: household),
            key: ValueKey(business.id),
          ),
        );
      case BusinessesPlace():
        return _Pane(
          title: 'Businesses',
          action: const _PaneAction('New business', Icons.add, BusinessForm()),
          holdsFeedbackButton: isRightmost,
          child: household.businesses.isEmpty
              ? const EEmptyState(
                  title: 'No businesses yet',
                  message: 'Save who works on your home.',
                  icon: Icons.storefront_outlined,
                )
              : _scrolling(BusinessesList(household: household)),
        );
      case TimelinePlace():
        return _timelinePane(context, household, today);
    }
  }

  Widget _timelinePane(
    BuildContext context,
    Household household,
    CalendarDay today,
  ) => _Pane(
    title: 'Timeline',
    action: const _PaneAction('New todo', Icons.add, TodoForm()),
    // Rightmost whenever it shows: its own pane in a wide window, else alone
    // in the middle.
    holdsFeedbackButton: true,
    child: TimelineList(household: household, today: today),
  );

  Widget _scrolling(Widget child, {Key? key}) =>
      EPageScrollView(key: key, child: child);
}

class const _PaneAction(
  final String label,
  final IconData icon,
  final Widget form,
);

/// A pane's title and its one action, over what scrolls.
class const _Pane({
  required final String title,
  required final _PaneAction action,
  required final Widget child,
  final Widget? footer,

  /// True for the pane at the window's top right, where the app's
  /// [FeedbackButton] sits.
  required final bool holdsFeedbackButton,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          ELayout.spaceLg,
          ELayout.spaceMd,
          ELayout.spaceSm,
          0,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: EText.title,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              tooltip: action.label,
              icon: Icon(action.icon),
              color: EColors.textTertiary,
              onPressed: () =>
                  HomeNavigation.openForm<Object>(context, action.form),
            ),
            if (holdsFeedbackButton) const FeedbackButton(),
          ],
        ),
      ),
      Expanded(child: child),
      ?footer,
    ],
  );
}
