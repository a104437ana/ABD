```
CREATE INDEX idx_commit_repo_created 
ON commit(repository_id, created_at DESC);

CREATE INDEX idx_repository_owner_pushed
ON repository(owner, pushed_at DESC);

CREATE INDEX idx_repository_description_fts
ON repository
USING GIN (to_tsvector('english', description));

CREATE INDEX idx_repo_lang_lang_repo
ON repository_languages (language_id, repository_id);

sudo -u postgres psql

ALTER SYSTEM SET shared_buffers = '4GB';

ALTER SYSTEM SET work_mem = '16MB';

ALTER SYSTEM SET checkpoint_timeout = '30min';

ALTER SYSTEM SET max_wal_size = '4GB';
```


```
sudo systemctl restart postgresql;
```








```
BEGIN;

DROP INDEX idx_commit_repo_created;

DROP INDEX idx_repository_owner_pushed;

DROP INDEX idx_repository_description_fts;

DROP INDEX idx_repo_lang_lang_repo;

COMMIT;
```
