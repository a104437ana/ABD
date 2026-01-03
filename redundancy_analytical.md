## Q1

#### REDUNDANCY:

```sql
ALTER TABLE ticket
ADD COLUMN is_validQ1_ticket BOOLEAN GENERATED ALWAYS AS (
    (status = 'merged' OR status = 'closed')
    AND length(data) > 300
    AND (title || data) LIKE '%perf%'
) STORED;
```

#### CONFIGS:

```sql
SET work_mem = '126MB';
SET max_parallel_workers = '4';
```

#### FINAL STRUCTURE:

```sql 
SELECT repository_id, ticket_id, created_by, type, title, time_to_close
FROM (
    SELECT t.repository_id, t.ticket_id, t.created_by, t.type, t.title, t.time_to_close,
        rank() OVER(PARTITION BY type ORDER BY time_to_close desc) AS rank
    FROM (
        SELECT repository_id, ticket_id, created_by, type,
       closed_at - opened_at AS time_to_close, title
    FROM ticket
    WHERE is_validQ1_ticket = TRUE
    ) t
    JOIN repository r ON r.id = t.repository_id
    JOIN users u ON u.username = t.created_by
    WHERE r.owner <> u.username
        AND NOT r.is_archived
)
WHERE rank <= 100
ORDER BY 4, 6 DESC;
```

## Q2

#### REDUNDANCY:

```sql
CREATE INDEX idx_star_month_repoId
ON star (date_trunc('month', starred_at), repository_id);

CREATE INDEX idx_repoLang_repo_size
ON repository_languages (repository_id, size DESC);
```

#### CONFIGS:

```sql
SET work_mem = '16MB';
SET max_parallel_workers = '2';
```

#### FINAL STRUCTURE:

```sql
WITH stars_per_month AS (
    SELECT repository_id, COUNT(*) AS star_count
    FROM star
    WHERE date_trunc('month', starred_at) = '2024-12-01'
    GROUP BY repository_id
),
top_repos AS (
    SELECT repository_id
    FROM stars_per_month
    ORDER BY star_count DESC
    LIMIT 25
),
top3_languages AS (
    SELECT rl.repository_id,
           (array_agg(l.name ORDER BY rl.size DESC))[:3] AS languages
    FROM repository_languages rl
    JOIN language l ON l.id = rl.language_id
    WHERE rl.repository_id IN (SELECT repository_id FROM top_repos)
    GROUP BY rl.repository_id
)
SELECT r.id,
       r.owner || '/' || r.name AS full_name,
       l.languages,
       s.star_count AS count
FROM top_repos t
JOIN repository r ON r.id = t.repository_id
LEFT JOIN stars_per_month s ON s.repository_id = r.id
LEFT JOIN top3_languages l ON l.repository_id = r.id
ORDER BY s.star_count DESC;
```

## Q3

#### REDUNDANCY:

```sql
CREATE INDEX idx_commit_createdAt ON commit(created_at);

CREATE INDEX idx_users_createdAt ON users(created_at);       

CREATE INDEX idx_repository_createdAt ON repository(created_at);

CREATE INDEX idx_star_starredAt ON star(starred_at);

CREATE INDEX idx_ticket_openedAt ON ticket(opened_at);

CREATE INDEX idx_ticket_closedAt ON ticket(closed_at)
WHERE closed_at IS NOT NULL;
```
#### CONFIGS:

```sql
SET work_mem = '16MB';
SET max_parallel_workers = '2';
```

#### FINAL STRUCTURE:

```sql
SELECT interval, event, SUM(count) AS count
FROM (
    SELECT date_bin('15 minutes', created_at, TIMESTAMP '2009-01-01') AS interval, 'commit' AS event, COUNT(*) AS count
    FROM commit
    WHERE created_at BETWEEN '2022-01-01' AND '2025-01-01'
    GROUP BY 1

    UNION ALL

    SELECT date_bin('15 minutes', opened_at, TIMESTAMP '2009-01-01') AS interval, 'ticket_opened' AS event, COUNT(*) AS count
    FROM ticket
    WHERE opened_at BETWEEN '2022-01-01' AND '2025-01-01'
    GROUP BY 1

    UNION ALL

    SELECT date_bin('15 minutes', closed_at, TIMESTAMP '2009-01-01') AS interval, 'ticket_closed' AS event, COUNT(*) AS count
    FROM ticket
    WHERE closed_at IS NOT NULL
      AND closed_at BETWEEN '2022-01-01' AND '2025-01-01'
    GROUP BY 1

    UNION ALL

    SELECT
        date_bin('15 minutes', created_at, TIMESTAMP '2009-01-01') AS interval, 'repository' AS event, COUNT(*) AS count
    FROM repository
    WHERE created_at BETWEEN '2022-01-01' AND '2025-01-01'
    GROUP BY 1

    UNION ALL

    SELECT date_bin('15 minutes', created_at, TIMESTAMP '2009-01-01') AS interval, 'user' AS event, COUNT(*) AS count
    FROM users
    WHERE created_at BETWEEN '2022-01-01' AND '2025-01-01'
    GROUP BY 1

    UNION ALL

    SELECT date_bin('15 minutes', starred_at, TIMESTAMP '2009-01-01') AS interval, 'star' AS event, COUNT(*) AS count
    FROM star
    WHERE starred_at BETWEEN '2022-01-01' AND '2025-01-01'
    GROUP BY 1
) t
GROUP BY interval, event
ORDER BY interval, event;
```

## Q4

#### REDUNDANCY:

```sql
CREATE INDEX idx_star_username_repo
ON star (username, repository_id);
```

#### CONFIGS:

```sql
SET work_mem = '4MB';
SET max_parallel_workers = '2';
```

#### FINAL STRUCTURE:

```sql
SELECT r.id, r.owner || '/' || r.name, r.description
FROM (
    SELECT s3.repository_id
    FROM users u
    JOIN star s1 ON u.username = s1.username
    JOIN star s2 ON s1.repository_id = s2.repository_id
        AND s1.username <> s2.username
    JOIN star s3 ON s3.username = s2.username
    WHERE u.username = 'christopherharmon25'
      AND s3.repository_id NOT IN (
          SELECT repository_id
          FROM star
          WHERE username = 'christopherharmon25'
      )
    GROUP BY s3.repository_id
    ORDER BY COUNT(*) DESC
    LIMIT 25
) top25_repos
JOIN repository r ON r.id = top25_repos.repository_id;
```

## DROPS

```sql
-- Q2
DROP INDEX IF EXISTS idx_star_month_repoId;
DROP INDEX IF EXISTS idx_repoLang_repo_size;

-- Q3
DROP INDEX IF EXISTS idx_commit_createdAt;
DROP INDEX IF EXISTS idx_users_createdAt;
DROP INDEX IF EXISTS idx_repository_createdAt;
DROP INDEX IF EXISTS idx_star_starredAt;
DROP INDEX IF EXISTS idx_ticket_openedAt;
DROP INDEX IF EXISTS idx_ticket_closedAt;

-- Q4
DROP INDEX IF EXISTS idx_star_username_repo;


```
