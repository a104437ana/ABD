```
BEGIN;

CREATE INDEX idx_commit_repo_created 
ON commit(repository_id, created_at DESC);

CREATE INDEX idx_repository_owner_pushed
ON repository(owner, pushed_at DESC);

CREATE INDEX idx_repository_description_fts
ON repository
USING GIN (to_tsvector('english', description));

CREATE INDEX idx_repo_lang_lang_repo
ON repository_languages (language_id, repository_id);

COMMIT;
```

```
BEGIN;

DROP INDEX idx_commit_repo_created;

DROP INDEX idx_repository_owner_pushed;

DROP INDEX idx_repository_description_fts;

DROP INDEX idx_repo_lang_lang_repo;

COMMIT;
```