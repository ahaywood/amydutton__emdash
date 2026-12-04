-- Make legal.title required while preserving existing values.
-- Apply once per database with Wrangler's transactional SQL file execution:
-- node_modules/.bin/wrangler d1 execute DB --local --file migrations/legal-title-required.sql
-- Existing entries must all have titles before this migration can succeed.

CREATE TABLE _legal_title_required_check (
  valid INTEGER NOT NULL CHECK (valid = 1)
);

INSERT INTO _legal_title_required_check (valid)
SELECT CASE WHEN
  (SELECT COUNT(*) FROM _emdash_fields
   WHERE slug = 'title' AND type = 'string'
     AND collection_id = (SELECT id FROM _emdash_collections WHERE slug = 'legal')) = 1
  AND NOT EXISTS (SELECT 1 FROM ec_legal WHERE title IS NULL OR trim(title) = '')
THEN 1 ELSE 0 END;

-- Match the NOT NULL / empty default used for required string fields by EmDash.
ALTER TABLE ec_legal ADD COLUMN title_required TEXT NOT NULL DEFAULT '';
UPDATE ec_legal SET title_required = title;
ALTER TABLE ec_legal DROP COLUMN title;
ALTER TABLE ec_legal RENAME COLUMN title_required TO title;

UPDATE _emdash_fields
SET required = 1
WHERE slug = 'title'
  AND collection_id = (SELECT id FROM _emdash_collections WHERE slug = 'legal');

DROP TABLE _legal_title_required_check;
