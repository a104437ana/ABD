```
BEGIN;

CREATE INDEX idx_repo_lang_lang_repo
ON repository_languages (language_id, repository_id);

CREATE INDEX idx_repository_owner_pushed
ON repository(owner, pushed_at DESC);

CREATE INDEX idx_repository_description_fts
ON repository
USING GIN (to_tsvector('english', description))
WITH (fastupdate = true);

COMMIT;
```