-- Make events.upcoming optional while preserving existing values.
-- Apply once to each database; this is a content-model migration.

ALTER TABLE ec_events
  ADD COLUMN upcoming_optional INTEGER DEFAULT 0;

UPDATE ec_events
  SET upcoming_optional = upcoming;

ALTER TABLE ec_events DROP COLUMN upcoming;

ALTER TABLE ec_events
  RENAME COLUMN upcoming_optional TO upcoming;

UPDATE _emdash_fields
SET required = 0
WHERE slug = 'upcoming'
  AND collection_id = (
    SELECT id FROM _emdash_collections
    WHERE slug = 'events'
  );
