import 'package:ethan_sync/ethan_sync.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../data/home_dao.dart';
import '../data/home_providers.dart';
import '../model/business.dart';
import '../model/home_record.dart';
import '../model/home_search.dart';
import '../model/household.dart';
import '../model/iso_day.dart';
import '../model/log_entry.dart';
import '../model/thing.dart';
import '../model/todo.dart';
import 'agent_record_kind.dart';

/// The loopback API behind `scripts/home_mcp.mjs`. It reads and writes
/// through the same DAO as the screens, so changes sync like any other.
class HomeAgentApiRoutes({required final ProviderContainer container}) {
  static const defaultPort = 8794;

  Future<HomeDao> get _dao => container.read(homeDaoProvider.future);

  void mount(Router router) {
    router
      ..get('/overview', _overview)
      ..get('/thing/<thingId>', _thingPage)
      ..post('/search', _search)
      ..post('/todos/<todoId>/complete', _completeTodo)
      ..put('/businesses/<businessId>/things', _setBusinessThings);
    for (final kind in AgentRecordKind.all) {
      router
        ..get('/${kind.path}', (Request request) => _list(kind))
        ..post('/${kind.path}', (Request request) => _add(kind, request))
        ..patch(
          '/${kind.path}/<id>',
          (Request request, String id) => _edit(kind, id, request),
        )
        ..delete(
          '/${kind.path}/<id>',
          (Request request, String id) => _delete(kind, id),
        );
    }
  }

  Future<Response> _overview(Request request) async {
    final Household household = await (await _dao).readHousehold();
    return jsonOk({
      'today': CalendarDay.today().isoDate,
      'nextUp': household.datedTodos.mapL(AgentRecordKind.todos.encode),
      'backlog': household.backlogTodos.mapL(AgentRecordKind.todos.encode),
      'needsDecision': household.thingsNeedingDecision.mapL(
        AgentRecordKind.things.encode,
      ),
      'inGoodShape': household.thingsInGoodShape.mapL(
        AgentRecordKind.things.encode,
      ),
      'homeNotes': household.notesOf().mapL(AgentRecordKind.notes.encode),
    });
  }

  /// One thing with everything that points at it.
  Future<Response> _thingPage(Request request, String thingId) async {
    final Household household = await (await _dao).readHousehold();
    final thing = AgentRecordKind.things.recordIn(household, thingId) as Thing;
    return jsonOk({
      'thing': AgentRecordKind.things.encode(thing),
      'facts': household.factsOf(thingId).mapL(AgentRecordKind.facts.encode),
      'todos': household.todos
          .where((todo) => todo.isOpen && todo.thingId == thingId)
          .mapL(AgentRecordKind.todos.encode),
      'estimates': household
          .estimatesOf(thingId)
          .mapL(AgentRecordKind.estimates.encode),
      'log': household.logEntries
          .whereL((entry) => entry.thingId == thingId)
          .sortedOn((entry) => entry.happenedOn, descending: true)
          .mapL(AgentRecordKind.logEntries.encode),
      'notes': household
          .notesOf(thingId: thingId)
          .mapL(AgentRecordKind.notes.encode),
      'businesses': household
          .businessesOf(thingId)
          .mapL(AgentRecordKind.businesses.encode),
    });
  }

  Future<Response> _search(Request request) async {
    final String query = (await request.readJsonObject()).requiredString(
      'query',
    );
    final found = HomeSearch(await (await _dao).readHousehold(), query);
    return jsonOk({
      'things': found.things.mapL(AgentRecordKind.things.encode),
      'todos': found.todos.mapL(AgentRecordKind.todos.encode),
      'logEntries': found.logEntries.mapL(AgentRecordKind.logEntries.encode),
      'estimates': found.estimates.mapL(AgentRecordKind.estimates.encode),
      'businesses': found.businesses.mapL(AgentRecordKind.businesses.encode),
      'notes': found.notes.mapL(AgentRecordKind.notes.encode),
    });
  }

  Future<Response> _list(AgentRecordKind kind) async {
    final Household household = await (await _dao).readHousehold();
    return jsonOk({kind.path: kind.recordsIn(household).mapL(kind.encode)});
  }

  Future<Response> _add(AgentRecordKind kind, Request request) async {
    final Map<String, dynamic> given = await request.readJsonObject();
    final HomeDao dao = await _dao;
    final HomeRecord record = kind.created(given, await dao.readHousehold());
    await dao.save([record]);
    return jsonOk({'saved': kind.encode(record)});
  }

  Future<Response> _edit(
    AgentRecordKind kind,
    String id,
    Request request,
  ) async {
    final Map<String, dynamic> changes = await request.readJsonObject();
    final HomeDao dao = await _dao;
    final Household household = await dao.readHousehold();
    final HomeRecord record = kind.edited(
      kind.recordIn(household, id),
      changes,
      household,
    );
    await dao.save([record]);
    return jsonOk({'saved': kind.encode(record)});
  }

  Future<Response> _delete(AgentRecordKind kind, String id) async {
    final HomeDao dao = await _dao;
    final HomeRecord record = kind.recordIn(await dao.readHousehold(), id);
    await dao.remove(record);
    return jsonOk({'deleted': kind.encode(record)});
  }

  Future<Response> _completeTodo(Request request, String todoId) async {
    final Map<String, dynamic> given = await request.readJsonObject();
    final CalendarDay? nextDueOn = _optionalDay(given.remove('nextDueOn'));
    final HomeDao dao = await _dao;
    final Household household = await dao.readHousehold();
    final todo = AgentRecordKind.todos.recordIn(household, todoId) as Todo;
    if (!todo.isOpen) {
      throw StateError('That todo was already done on ${todo.completedOn}.');
    }
    if (nextDueOn != null && todo.repeat == null) {
      throw ArgumentError('"nextDueOn" is only for a todo that repeats.');
    }
    final entry =
        AgentRecordKind.logEntries.created({
              'title': todo.doneTitle,
              'happenedOn': CalendarDay.today().isoDate,
              ...given,
              'todoId': todo.id,
              if (todo.thingId != null) 'thingId': todo.thingId,
            }, household)
            as LogEntry;
    await dao.completeTodo(todo, entry, nextDueOn: nextDueOn);
    return jsonOk({
      'logEntry': AgentRecordKind.logEntries.encode(entry),
      'todo': AgentRecordKind.todos.encode(
        todo.doneOn(entry.happenedOn, nextDueOn: nextDueOn),
      ),
    });
  }

  CalendarDay? _optionalDay(Object? given) {
    if (given == null) return null;
    final CalendarDay? day = given is String ? given.asCalendarDay : null;
    return day ??
        (throw ArgumentError('"nextDueOn" must be a date like 2026-03-08.'));
  }

  Future<Response> _setBusinessThings(
    Request request,
    String businessId,
  ) async {
    final Object? thingIds = (await request.readJsonObject())['thingIds'];
    if (thingIds is! List || thingIds.any((id) => id is! String)) {
      throw ArgumentError('"thingIds" must be a list of ids.');
    }
    final HomeDao dao = await _dao;
    final Household household = await dao.readHousehold();
    AgentRecordKind.businesses.recordIn(household, businessId);
    for (final thingId in thingIds.cast<String>()) {
      AgentRecordKind.things.recordIn(household, thingId);
    }
    for (final link in household.thingBusinesses) {
      if (link.businessId == businessId && !thingIds.contains(link.thingId)) {
        await dao.remove(link);
      }
    }
    await dao.save([
      for (final thingId in thingIds.cast<String>())
        ThingBusiness(thingId: thingId, businessId: businessId),
    ]);
    return jsonOk({'businessId': businessId, 'thingIds': thingIds});
  }
}
