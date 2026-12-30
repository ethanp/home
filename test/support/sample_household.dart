import 'package:ethan_utils/ethan_utils.dart';
import 'package:home/model/business.dart';
import 'package:home/model/estimate.dart';
import 'package:home/model/home_note.dart';
import 'package:home/model/home_record.dart';
import 'package:home/model/log_entry.dart';
import 'package:home/model/repeat_interval.dart';
import 'package:home/model/thing.dart';
import 'package:home/model/thing_icon.dart';
import 'package:home/model/todo.dart';

/// An invented home, dated around [today]. Nothing in it is anyone's.
class const SampleHousehold(final CalendarDay today) {
  static const waterHeater = Thing(
    id: 'water-heater',
    name: 'Water heater',
    icon: ThingIcon.heating,
    condition: ThingCondition.broken,
    isBacklogged: true,
    expectedUse: 'Every day',
  );
  static const fence = Thing(
    id: 'fence',
    name: 'Back fence',
    icon: ThingIcon.yard,
    condition: ThingCondition.aging,
    statusLine: 'Two posts are leaning',
  );
  static const filters = Thing(
    id: 'filters',
    name: 'Filters',
    icon: ThingIcon.filter,
  );
  static const bicycle = Thing(
    id: 'bicycle',
    name: 'Bicycle',
    icon: ThingIcon.other,
  );
  static const plumber = Business(
    id: 'plumber',
    name: 'Example Plumbing',
    area: 'Plumbing',
    phone: '(555) 010-0134',
    website: 'example.com',
    wouldUseAgain: WouldUseAgain.yes,
  );
  static const bikeShop = Business(
    id: 'bike-shop',
    name: 'Corner Bike Shop',
    area: 'Bicycles',
  );

  Todo get airFilters => Todo(
    id: 'air-filters',
    thingId: filters.id,
    title: 'Change air filters',
    dueOn: today.plusDays(5),
    repeat: RepeatInterval.quarterly,
  );
  Todo get humidifierPad => Todo(
    id: 'humidifier-pad',
    thingId: filters.id,
    title: 'Replace humidifier pad',
    dueOn: today.plusDays(110),
    repeat: RepeatInterval.yearly,
  );
  Todo get tuneUp => Todo(
    id: 'tune-up',
    thingId: bicycle.id,
    title: 'Schedule a tune-up',
    dueOn: today.plusDays(40),
  );
  Todo get stainFence => Todo(
    id: 'stain-fence',
    thingId: fence.id,
    title: 'Stain the fence',
    waitingReason: 'Wait for dry weather',
  );

  List<HomeRecord> get records => [
    waterHeater,
    fence,
    filters,
    bicycle,
    plumber,
    bikeShop,
    airFilters,
    humidifierPad,
    tuneUp,
    stainFence,
    const ThingFact(
      id: 'filter-size',
      thingId: 'filters',
      label: 'Air filter size',
      value: '16 x 20 x 1',
    ),
    for (final (index, daysAgo) in [86, 177, 268].indexed)
      LogEntry(
        id: 'air-filters-$index',
        thingId: filters.id,
        todoId: 'air-filters',
        title: 'Air filters changed',
        happenedOn: today.plusDays(-daysAgo),
        costCents: 2400,
      ),
    LogEntry(
      id: 'tire',
      thingId: bicycle.id,
      businessId: bikeShop.id,
      title: 'Back tire replaced',
      happenedOn: today.plusDays(-30),
      costCents: 4550,
      note: 'Wider tire than before',
    ),
    Estimate(
      id: 'valve',
      thingId: waterHeater.id,
      businessId: plumber.id,
      title: 'Replace the valve',
      amountCents: 42000,
      expectedLifeYears: 3,
      receivedOn: today.plusDays(-20),
    ),
    Estimate(
      id: 'new-heater',
      thingId: waterHeater.id,
      title: 'New water heater',
      amountCents: 210050,
      expectedLifeYears: 12,
      receivedOn: today.plusDays(-12),
    ),
    HomeNote(
      id: 'heater-note',
      thingId: waterHeater.id,
      body: 'The pilot light goes out when it is windy.',
      writtenOn: today.plusDays(-21),
    ),
  ];
}
