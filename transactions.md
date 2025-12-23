```
BEGIN;

CREATE INDEX idx_commit_repo_created_desc ON commit(repository_id, created_at DESC);
CREATE INDEX idx_star_repo ON star(repository_id);
CREATE INDEX idx_repo_languages_repo ON repository_languages(repository_id);
CREATE INDEX idx_repo_topics_repo ON repository_topics(repository_id);
CREATE INDEX idx_repo_license_repo ON repository_license(repository_id);

CREATE INDEX idx_repository_owner_pushed
ON repository(owner, pushed_at DESC);

CREATE INDEX idx_repository_description_fts
ON repository
USING GIN (to_tsvector('english', description));

COMMIT;
```

```
BEGIN;

DROP INDEX idx_commit_repo_created_desc;
DROP INDEX idx_star_repo;
DROP INDEX idx_repo_languages_repo;
DROP INDEX idx_repo_topics_repo;
DROP INDEX idx_repo_license_repo;

DROP INDEX idx_repository_owner_pushed;

DROP INDEX idx_repository_description_fts;

COMMIT;
```