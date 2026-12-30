import 'package:ethan_ui/ethan_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../businesses/business_page.dart';
import '../businesses/businesses_page.dart';
import '../things/thing_page.dart';
import '../timeline/timeline_page.dart';

/// Somewhere in the app that a row can lead to.
sealed class const HomePlace() {
  Widget get page;
}

class const ThingPlace(final String thingId) extends HomePlace {
  @override
  Widget get page => ThingPage(thingId: thingId);
}

class const BusinessPlace(final String businessId) extends HomePlace {
  @override
  Widget get page => BusinessPage(businessId: businessId);
}

class const BusinessesPlace() extends HomePlace {
  @override
  Widget get page => const BusinessesPage();
}

class const TimelinePlace() extends HomePlace {
  @override
  Widget get page => const TimelinePage();
}

/// Takes a row's tap to its place: into the middle pane where a window has
/// panes, which wrap themselves in one of these, or else onto a page.
class const HomeNavigation({
  super.key,
  required final ValueChanged<HomePlace> onShow,
  required super.child,
}) extends InheritedWidget {
  static void show(BuildContext context, HomePlace place) {
    final HomeNavigation? panes = _maybeOf(context);
    if (panes == null) {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => place.page),
      );
      return;
    }
    panes.onShow(place);
  }

  static bool isBesidePanes(BuildContext context) => _maybeOf(context) != null;

  /// Opens [form] over the app: a dialog beside panes, a full page on a phone.
  /// Answers with what the form was closed with.
  static Future<Result?> openForm<Result>(BuildContext context, Widget form) {
    final HomeNavigation? panes = _maybeOf(context);
    if (panes == null) {
      return Navigator.of(context, rootNavigator: true).push<Result>(
        MaterialPageRoute<Result>(
          fullscreenDialog: true,
          builder: (_) => form,
        ),
      );
    }
    return showDialog<Result>(
      context: context,
      builder: (_) => HomeNavigation(
        onShow: panes.onShow,
        child: Dialog(
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: ELayout.borderRadiusLg,
          ),
          child: SizedBox(width: 620, height: 760, child: form),
        ),
      ),
    );
  }

  static HomeNavigation? _maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<HomeNavigation>();

  @override
  bool updateShouldNotify(HomeNavigation oldWidget) => false;
}
