-- home role bootstrap
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'home') THEN
    CREATE ROLE home LOGIN;
  END IF;
END
$$;

ALTER ROLE home WITH REPLICATION;
