# Ideias

eu apliquei o q esta marcado com ✅

### getRepositoriesByLanguage

table **repository_languages**
seq scan -> index scan ✅
```
CREATE INDEX idx_repo_lang_lang_repo
ON repository_languages (language_id, repository_id);
```
table **repository**
seq scan + sort -> seq scan apesar do index ❌

piora pk passa de um
hash join + sort -> nested join
paraleliza bem -> não paraleliza

assim, apesar d evitarmos um sort, pioramos o tempo
```
CREATE INDEX idx_repository_created_at_desc
ON repository (created_at DESC);
```

------

```
explain analyze select r.id, r.name, r.owner, r.description
            from repository r
            join repository_languages rl on rl.repository_id = r.id
            join language l on l.id = rl.language_id
            where l.id = 399
            order by r.created_at desc
            limit 100;
```

(ia tirar joins desnecessarios do codigo, mas nsei se vale a pena sequer)

```
explain analyze select r.id, r.name, r.owner, r.description
            from repository r
            join repository_languages rl on rl.repository_id = r.id
            where lr.language_id = 399
            order by r.created_at desc
            limit 100;
```


### getUserRepositories

table **repository**
seq scan -> index scan ❌
Inicial:
https://explain.dalibo.com/plan/ea245gb1259cg994#plan
```
CREATE INDEX idx_repository_owner
ON repository(owner);
```

-> ideia melhor

table **repository**
seq scan + sort -> index scan ✅
```
CREATE INDEX idx_repository_owner_pushed
ON repository(owner, pushed_at DESC);
```

-----

```
explain analyze select r.id, r.name, r.description
            from repository r
            join users u on u.username = r.owner
            where u.username = 'microsoft'
            order by pushed_at desc
            limit 10;
```

(ia tirar joins desnecessarios do codigo, mas nsei se vale a pena sequer)

```
explain analyze select r.id, r.name, r.description
            from repository r
            where r.owner = 'microsoft'
            order by pushed_at desc
            limit 10;
```
Query sem o join e sem indice:
https://explain.dalibo.com/plan/a3cce95625692cde
Query sem o join e com indice:
https://explain.dalibo.com/plan/h1cabd59g4532gc7
### searchRepositoryByDescription

seq scan -> index scan por tokens ✅
```
CREATE INDEX idx_repository_description_fts
ON repository
USING GIN (to_tsvector('english', description))
WITH (fastupdate = true);
```

## Resultado atual
```
Response time per function (ms)
-------------------------------
CreateRepository = 2.535
StarRepository = 2.876
CreateCommit = 3.826
CreateTicket = 2.682
CloseTicket = 2.801
GetRepositoryInfo = 8.722
GetRepositoriesByLanguage = 228.297
GetUserInfo = 1.571
GetTicketInfo = 0.885
SearchRepositories = 34.190

Overall metrics
---------------
throughput (txn/s) = 972.277
response time (ms) = 16.510
abort rate (%) = 0.000
```
