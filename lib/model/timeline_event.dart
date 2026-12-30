import 'package:ethan_utils/ethan_utils.dart';

import 'estimate.dart';
import 'log_entry.dart';

/// Something that happened, as the timeline and logs list it.
sealed class const TimelineEvent() {
  CalendarDay get day;
  String get title;
  String? get thingId;
  String? get businessId;
  int? get costCents;
  String? get note;
}

class const LoggedEvent(final LogEntry entry) extends TimelineEvent {
  @override
  CalendarDay get day => entry.happenedOn;
  @override
  String get title => entry.title;
  @override
  String? get thingId => entry.thingId;
  @override
  String? get businessId => entry.businessId;
  @override
  int? get costCents => entry.costCents;
  @override
  String? get note => entry.note;
}

class const EstimateReceived(final Estimate estimate) extends TimelineEvent {
  @override
  CalendarDay get day => estimate.receivedOn!;
  @override
  String get title => 'Estimate: ${estimate.title}';
  @override
  String? get thingId => estimate.thingId;
  @override
  String? get businessId => estimate.businessId;
  @override
  int? get costCents => estimate.amountCents;
  @override
  String? get note => estimate.note;
}
