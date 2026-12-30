import 'package:powersync/powersync.dart';

/// Mirrors the Postgres tables in `db/init.sql`. PowerSync adds `id` itself.
const Schema homeSchema = Schema([
  Table('things', [
    Column.text('name'),
    Column.text('icon'),
    Column.text('condition'),
    Column.text('status_line'),
    Column.integer('is_backlogged'),
    Column.text('expected_use'),
    ..._bookkeeping,
  ]),
  Table('thing_facts', [
    Column.text('thing_id'),
    Column.text('label'),
    Column.text('fact_value'),
    ..._bookkeeping,
  ]),
  Table('todos', [
    Column.text('thing_id'),
    Column.text('title'),
    Column.text('due_on'),
    Column.integer('repeat_months'),
    Column.text('waiting_reason'),
    Column.text('note'),
    Column.text('completed_on'),
    ..._bookkeeping,
  ]),
  Table('log_entries', [
    Column.text('thing_id'),
    Column.text('todo_id'),
    Column.text('business_id'),
    Column.text('title'),
    Column.text('happened_on'),
    Column.integer('cost_cents'),
    Column.text('note'),
    ..._bookkeeping,
  ]),
  Table('estimates', [
    Column.text('thing_id'),
    Column.text('business_id'),
    Column.text('title'),
    Column.integer('amount_cents'),
    Column.real('retirement_delay_months'),
    Column.real('expected_life_years'),
    Column.text('received_on'),
    Column.text('note'),
    Column.integer('is_chosen'),
    ..._bookkeeping,
  ]),
  Table('businesses', [
    Column.text('name'),
    Column.text('area'),
    Column.text('phone'),
    Column.text('address'),
    Column.text('website'),
    Column.text('would_use_again'),
    ..._bookkeeping,
  ]),
  Table('thing_businesses', [
    Column.text('thing_id'),
    Column.text('business_id'),
    ..._bookkeeping,
  ]),
  Table('notes', [
    Column.text('thing_id'),
    Column.text('business_id'),
    Column.text('body'),
    Column.text('written_on'),
    ..._bookkeeping,
  ]),
]);

const _bookkeeping = [
  Column.text('created_at'),
  Column.text('updated_at'),
  Column.integer('is_deleted'),
];
