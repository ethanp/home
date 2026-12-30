-- home schema for PowerSync (TEXT ids, ISO dates and timestamps as TEXT).
-- Rows are soft-deleted with is_deleted, so a removal syncs like any edit.
-- References carry no foreign keys: rows can upload in any order.

CREATE TABLE IF NOT EXISTS things (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    icon TEXT NOT NULL,
    condition TEXT NOT NULL,
    status_line TEXT,
    is_backlogged INTEGER NOT NULL DEFAULT 0,
    expected_use TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    is_deleted INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS thing_facts (
    id TEXT PRIMARY KEY,
    thing_id TEXT NOT NULL,
    label TEXT NOT NULL,
    fact_value TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    is_deleted INTEGER NOT NULL DEFAULT 0
);

-- due_on is NULL in the backlog. A repeating todo stays open: finishing it
-- writes a log entry and moves due_on.
CREATE TABLE IF NOT EXISTS todos (
    id TEXT PRIMARY KEY,
    thing_id TEXT,
    title TEXT NOT NULL,
    due_on TEXT,
    repeat_months INTEGER,
    waiting_reason TEXT,
    note TEXT,
    completed_on TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    is_deleted INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS log_entries (
    id TEXT PRIMARY KEY,
    thing_id TEXT,
    todo_id TEXT,
    business_id TEXT,
    title TEXT NOT NULL,
    happened_on TEXT NOT NULL,
    cost_cents INTEGER,
    note TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    is_deleted INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS estimates (
    id TEXT PRIMARY KEY,
    thing_id TEXT NOT NULL,
    business_id TEXT,
    title TEXT NOT NULL,
    amount_cents INTEGER,
    retirement_delay_months DOUBLE PRECISION,
    expected_life_years DOUBLE PRECISION,
    received_on TEXT,
    note TEXT,
    is_chosen INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    is_deleted INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS businesses (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    area TEXT NOT NULL,
    phone TEXT,
    address TEXT,
    website TEXT,
    would_use_again TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    is_deleted INTEGER NOT NULL DEFAULT 0
);

-- id is '<thing_id>:<business_id>', so two devices linking the same pair
-- write the same row.
CREATE TABLE IF NOT EXISTS thing_businesses (
    id TEXT PRIMARY KEY,
    thing_id TEXT NOT NULL,
    business_id TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    is_deleted INTEGER NOT NULL DEFAULT 0
);

-- A note is about a thing, a business, or neither (the home itself).
CREATE TABLE IF NOT EXISTS notes (
    id TEXT PRIMARY KEY,
    thing_id TEXT,
    business_id TEXT,
    body TEXT NOT NULL,
    written_on TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    is_deleted INTEGER NOT NULL DEFAULT 0
);
