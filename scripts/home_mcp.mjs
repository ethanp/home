#!/usr/bin/env node
// Stdio MCP server for the Home app: things, todos, log, estimates,
// businesses and notes, proxied to the loopback agent API the macOS app
// serves (lib/agent_api/). The server itself is ethan_sync's shared proxy;
// this file declares the Home tools.
import { homedir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { runAgentApiMcpServer } from '../../ethan_sync/scripts/agent_api_mcp.mjs';

const text = (maxLength, description) => ({ type: 'string', minLength: 1, maxLength, description });
const id = (description) => text(64, description);
const day = (description) => ({ type: 'string', pattern: '^\\d{4}-\\d{2}-\\d{2}$', description });
const amount = (description) => ({ type: 'number', minimum: 0, description });
const flag = (description) => ({ type: 'boolean', description });
const choice = (values, description) => ({ type: 'string', enum: values, description });
const object = (properties, required = []) => ({
  type: 'object', properties, required, additionalProperties: false,
});
const orNull = (schema) => ({ anyOf: [schema, { type: 'null' }] });

const thingId = id('Id of the thing it is about, from get_overview.');
const businessId = id('Id of the business, from list_businesses.');

/** The records an agent writes, with the fields the agent API takes. */
const kinds = {
  thing: {
    path: 'things',
    about: 'a thing at home that is looked after: an appliance, a car, a set of filters',
    required: ['name'],
    kept: ['icon', 'condition', 'isBacklogged'],
    fields: {
      name: text(80),
      icon: choice(['filter', 'car', 'cooling', 'heating', 'pool', 'water', 'power', 'appliance',
        'laundry', 'roof', 'door', 'garage', 'yard', 'paint', 'safety', 'other'], 'Its picture.'),
      condition: choice(['good', 'aging', 'broken'],
        'aging and broken put it under "Needs a decision". Defaults to good.'),
      statusLine: text(120, 'One short line under its name, such as what is wrong with it.'),
      isBacklogged: flag('true when a decision about it is knowingly put off.'),
      expectedUse: text(80, 'How much use it is likely to get, shown beside its estimates.'),
    },
  },
  fact: {
    path: 'facts',
    about: 'a fact about a thing worth looking up later, such as a filter size or a model number',
    required: ['thingId', 'label', 'value'],
    kept: ['thingId'],
    fields: { thingId, label: text(60, 'Such as "Filter size".'), value: text(400) },
  },
  todo: {
    path: 'todos',
    about: 'something to do. Without dueOn it sits in the backlog. With repeatMonths it comes back after each completion',
    required: ['title'],
    fields: {
      thingId,
      title: text(160, 'Starts with a verb, such as "Change air filters".'),
      dueOn: day('Due date, YYYY-MM-DD. Leave it out when no date is known; never make one up.'),
      repeatMonths: { type: 'integer', minimum: 1, maximum: 240, description: 'Months between times.' },
      waitingReason: text(400, 'Why it is in the backlog.'),
      note: text(2000),
    },
  },
  log_entry: {
    path: 'log-entries',
    about: 'something that already happened. To finish an open todo use complete_todo instead, which also moves its date',
    required: ['title', 'happenedOn'],
    fields: {
      thingId,
      todoId: id('The todo this was a completion of, for a past date of a repeating todo.'),
      businessId,
      title: text(160, 'Such as "Air filters changed".'),
      happenedOn: day('The day it happened, YYYY-MM-DD.'),
      cost: amount('Dollars.'),
      note: text(2000),
    },
  },
  estimate: {
    path: 'estimates',
    about: 'what a fix for a thing would cost and what paying for it would mean',
    required: ['thingId', 'title'],
    kept: ['thingId', 'isChosen'],
    fields: {
      thingId,
      businessId,
      title: text(160, 'What it repairs.'),
      amount: amount('Dollars. Leave it out when unknown.'),
      retirementDelayMonths: amount('Months later retirement would come after paying it.'),
      expectedLifeYears: amount('Years the fix is expected to last.'),
      receivedOn: day('The day it came in, YYYY-MM-DD.'),
      note: text(2000),
      isChosen: flag('true for the fix that was picked.'),
    },
  },
  business: {
    path: 'businesses',
    about: 'a company or person who works on the home or its things',
    required: ['name', 'area'],
    fields: {
      name: text(120),
      area: text(60, 'What they do, which groups the list, such as "Heating and cooling".'),
      phone: text(40),
      address: text(200),
      website: text(200),
      wouldUseAgain: choice(['yes', 'maybe', 'no'], 'Only when the person said so.'),
    },
  },
  note: {
    path: 'notes',
    about: 'a note on a thing, on a business, or on the home as a whole when neither is given',
    required: ['body', 'writtenOn'],
    fields: {
      thingId, businessId,
      body: text(8000, 'Close to the person\'s own words.'),
      writtenOn: day('YYYY-MM-DD; today unless they say otherwise.'),
    },
  },
};

const named = (kind) => kind.replace('_', ' ');
const article = (kind) => (/^[aeiou]/.test(kind) ? 'an' : 'a');

const addTool = ([kind, { path, about, required, fields }]) => ({
  name: `add_${kind}`,
  description: `Add ${about}. Leave out what is not known.`,
  inputSchema: object(fields, required),
  annotations: { openWorldHint: false },
  toRequest: (args) => ['POST', `/${path}`, args],
});

const editTool = ([kind, { path, required, fields, kept = [] }]) => ({
  name: `edit_${kind}`,
  description: `Change ${article(kind)} ${named(kind)}. Only the given fields change; null clears an optional one.`,
  inputSchema: object({
    id: id(`Id of the ${named(kind)}.`),
    changes: {
      ...object(Object.fromEntries(Object.entries(fields).map(([field, schema]) =>
        [field, required.includes(field) || kept.includes(field) ? schema : orNull(schema)]))),
      minProperties: 1,
    },
  }, ['id', 'changes']),
  annotations: { idempotentHint: true, openWorldHint: false },
  toRequest: ({ id, changes }) => ['PATCH', `/${path}/${encodeURIComponent(id)}`, changes],
});

const readTool = (name, description, path) => ({
  name,
  description,
  inputSchema: object({}),
  annotations: { readOnlyHint: true, openWorldHint: false },
  toRequest: () => ['GET', path],
});

const tools = [
  readTool('get_overview', 'Read the state of the home in one call: dated todos soonest first, the backlog, things that need a decision, things in good shape, and notes about the home. Call this first; it gives the ids the other tools take.', '/overview'),
  {
    name: 'get_thing',
    description: 'Read one thing with its facts, open todos, estimates, log, notes and businesses.',
    inputSchema: object({ thingId }, ['thingId']),
    annotations: { readOnlyHint: true, openWorldHint: false },
    toRequest: ({ thingId }) => ['GET', `/thing/${encodeURIComponent(thingId)}`],
  },
  {
    name: 'search_home',
    description: 'Find things, open todos, log entries, estimates, businesses and notes that hold every word of a query.',
    inputSchema: object({ query: text(200) }, ['query']),
    annotations: { readOnlyHint: true, openWorldHint: false },
    toRequest: (args) => ['POST', '/search', args],
  },
  readTool('list_log', 'List everything logged across the home, with dates, costs and who did it.', '/log-entries'),
  readTool('list_businesses', 'List the saved businesses with their contact details.', '/businesses'),
  ...Object.entries(kinds).flatMap((kind) => [addTool(kind), editTool(kind)]),
  {
    name: 'complete_todo',
    description: 'Mark a todo done: logs it and, when it repeats, moves it to its next date.',
    inputSchema: object({
      todoId: id('Id of the todo, from get_overview or get_thing.'),
      happenedOn: day('The day it was done, YYYY-MM-DD. Today when left out.'),
      title: text(160, 'How the log reads. Taken from the todo when left out.'),
      businessId: id('Who did it, from list_businesses. Left out: done at home.'),
      cost: amount('Dollars.'),
      note: text(2000),
      nextDueOn: day('Next date of a repeating todo. One interval later when left out.'),
    }, ['todoId']),
    annotations: { openWorldHint: false },
    toRequest: ({ todoId, ...completion }) =>
      ['POST', `/todos/${encodeURIComponent(todoId)}/complete`, completion],
  },
  {
    name: 'set_business_things',
    description: 'Say which things a business works on, replacing the list. Things it logged work on or quoted for show up without this.',
    inputSchema: object({
      businessId,
      thingIds: { type: 'array', items: id('Id of a thing.'), maxItems: 100 },
    }, ['businessId', 'thingIds']),
    annotations: { idempotentHint: true, openWorldHint: false },
    toRequest: ({ businessId, thingIds }) =>
      ['PUT', `/businesses/${encodeURIComponent(businessId)}/things`, { thingIds }],
  },
  {
    name: 'delete_record',
    description: 'Delete one record, only when the person asked. Deleting a thing also removes its facts, estimates and open todos; its log and notes stay.',
    inputSchema: object({
      kind: choice(Object.keys(kinds), 'What the id is of.'),
      id: id('Id of the record.'),
    }, ['kind', 'id']),
    annotations: { destructiveHint: true, openWorldHint: false },
    toRequest: ({ kind, id }) => ['DELETE', `/${kinds[kind].path}/${encodeURIComponent(id)}`],
  },
];

runAgentApiMcpServer({
  serverName: 'home',
  version: '1.0.0',
  instructions: 'Home maintenance in the running Home macOS app: things at home with their todos, log, estimates, facts, notes and businesses. ' +
    'Call get_overview first. Save only what the person said: leave a date, price or business out rather than guess it. ' +
    'When they say something was done, finish its todo with complete_todo; use add_log_entry only when no todo matches.',
  appRoot: join(dirname(fileURLToPath(import.meta.url)), '..'),
  portFilePath: join(homedir(), 'Library', 'Application Support', 'com.ethan.home', 'agent_api_port'),
  defaultPort: 8794,
  tools,
});
