import 'dart:convert';
import 'dart:io';

import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/agent_api/agent_record_kind.dart';
import 'package:home/agent_api/home_agent_api_routes.dart';
import 'package:home/data/home_providers.dart';
import 'package:home/model/household.dart';
import 'package:home/model/todo.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'support/in_memory_home_dao.dart';
import 'support/sample_household.dart';

void main() {
  final sample = SampleHousehold(CalendarDay.today());
  late InMemoryHomeDao dao;
  late Router router;

  setUp(() {
    dao = InMemoryHomeDao(sample.records);
    final container = ProviderContainer(
      overrides: [homeDaoProvider.overrideWith((ref) async => dao)],
    );
    addTearDown(container.dispose);
    router = Router();
    HomeAgentApiRoutes(container: container).mount(router);
  });

  Future<Map<String, dynamic>> call(
    String method,
    String path, [
    Object? body,
  ]) async {
    final Response response = await router.call(
      Request(
        method,
        Uri.parse('http://localhost$path'),
        body: body == null ? null : jsonEncode(body),
      ),
    );
    expect(response.statusCode, 200, reason: path);
    return jsonDecode(await response.readAsString()) as Map<String, dynamic>;
  }

  test('the overview and a thing carry ids and readable values', () async {
    final overview = await call('GET', '/overview');
    expect((overview['nextUp'] as List).first, containsPair('repeatMonths', 3));
    expect((overview['needsDecision'] as List).first['condition'], 'broken');
    final heater = await call('GET', '/thing/water-heater');
    expect((heater['estimates'] as List).first['amount'], 420);
    expect(heater['businesses'], hasLength(1));
  });

  test('add, edit and delete go through every kind', () async {
    const given = {
      'things': {'name': 'Gutters'},
      'facts': {'thingId': 'fence', 'label': 'Height', 'value': '6 ft'},
      'todos': {'title': 'Oil the gate', 'dueOn': '2027-04-01'},
      'log-entries': {
        'title': 'Painted',
        'happenedOn': '2026-05-01',
        'cost': 12.5,
      },
      'estimates': {'thingId': 'fence', 'title': 'New posts', 'amount': 300},
      'businesses': {'name': 'Fence Co', 'area': 'Fences'},
      'notes': {'body': 'Trash day moved', 'writtenOn': '2026-06-01'},
    };
    for (final kind in AgentRecordKind.all) {
      final Map<String, Object> fields = given[kind.path]!;
      final added = (await call('POST', '/${kind.path}', fields))['saved'];
      expect(added, allOf(fields.entries.mapL((f) => containsPair(f.key, f.value))));
      final String path = '/${kind.path}/${added['id']}';
      final edited = (await call('PATCH', path, fields))['saved'];
      expect(edited, added);
      await call('DELETE', path);
      final listed = await call('GET', '/${kind.path}');
      expect(jsonEncode(listed), isNot(contains(added['id'])));
    }
  });

  test('null clears an optional field and leaves the rest', () async {
    final saved = (await call('PATCH', '/things/fence', {
      'statusLine': null,
    }))['saved'];
    expect(saved, isNot(contains('statusLine')));
    expect(saved['condition'], 'aging');
  });

  test('completing a todo logs it and gives the next date', () async {
    final CalendarDay today = CalendarDay.today();
    final done = await call('POST', '/todos/air-filters/complete', {
      'cost': 20,
      'nextDueOn': today.plusDays(60).isoDate,
    });
    expect(done['logEntry']['title'], 'Air filters changed');
    expect(done['logEntry']['happenedOn'], today.isoDate);
    final Household household = dao.household;
    final Todo todo = household.todos.firstWhere(
      (todo) => todo.id == 'air-filters',
    );
    expect(todo.dueOn, today.plusDays(60));
  });

  test('a business is tied to exactly the things given', () async {
    Set<String> linked() => dao.household.thingBusinesses
        .where((link) => link.businessId == 'plumber')
        .map((link) => link.thingId)
        .toSet();
    await call('PUT', '/businesses/plumber/things', {
      'thingIds': ['fence', 'filters'],
    });
    await call('PUT', '/businesses/plumber/things', {
      'thingIds': ['filters'],
    });
    expect(linked(), {'filters'});
  });

  test('bad input is refused and changes nothing', () async {
    final int before = dao.household.todos.length;
    for (final body in [
      {'title': ''},
      {'title': 'A', 'dueOn': '2027-02-30'},
      {'title': 'A', 'thingId': 'nothing'},
      {'title': 'A', 'repeatMonths': 0},
      {'title': 'A', 'due': '2027-02-01'},
    ]) {
      await expectLater(
        router.call(
          Request(
            'POST',
            Uri.parse('http://localhost/todos'),
            body: jsonEncode(body),
          ),
        ),
        throwsArgumentError,
      );
    }
    expect(dao.household.todos, hasLength(before));
  });

  test('the MCP server offers exactly the fields the API takes', () async {
    final Process server = await Process.start('node', [
      'scripts/home_mcp.mjs',
    ]);
    server.stdin.writeln('{"jsonrpc":"2.0","id":1,"method":"tools/list"}');
    final String line = await server.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .first;
    server.kill();
    final tools = {
      for (final tool in jsonDecode(line)['result']['tools'] as List)
        tool['name'] as String: tool['inputSchema'] as Map<String, dynamic>,
    };
    for (final kind in AgentRecordKind.all) {
      final String name = kind.label.replaceAll(' ', '_');
      final Set<String> taken = kind.fields.map((field) => field.key).toSet()
        ..remove('completedOn');
      final add = tools['add_$name']!['properties'] as Map;
      final edit =
          tools['edit_$name']!['properties']['changes']['properties'] as Map;
      expect(add.keys.toSet(), taken, reason: name);
      expect(edit.keys.toSet(), taken, reason: name);
    }
  }, skip: _nodeIsMissing ? 'node is not installed' : false);
}

bool get _nodeIsMissing {
  try {
    return Process.runSync('node', ['--version']).exitCode != 0;
  } on ProcessException {
    return true;
  }
}
