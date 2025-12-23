# Inicio (sem otimizacao)

![alt text](image.png)

# Insert Repo
```
projetoabd=> EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO repository (name, owner, description)
VALUES ('test', 'me', 'desc');
                                             QUERY PLAN                                              
-----------------------------------------------------------------------------------------------------
 Insert on repository  (cost=0.00..0.01 rows=0 width=0) (actual time=0.304..0.304 rows=0.00 loops=1)
   Buffers: shared hit=42 read=12 dirtied=4
   ->  Result  (cost=0.00..0.01 rows=1 width=157) (actual time=0.109..0.109 rows=1.00 loops=1)
         Buffers: shared hit=11 read=4 dirtied=1
 Planning:
   Buffers: shared hit=7 read=3
 Planning Time: 0.143 ms
 Execution Time: 0.343 ms
(8 rows)

```
https://explain.dalibo.com/plan/c7ceb647e1216b78

inserts nao da pa otimizar com indices acho 

# UPdate
```
projetoabd=> BEGIN;

EXPLAIN (ANALYZE, BUFFERS)
UPDATE repository
SET disk_usage_kb = disk_usage_kb + 1024,
    pushed_at = now()
WHERE id = 123;

ROLLBACK;
BEGIN
                                                              QUERY PLAN                                                              
--------------------------------------------------------------------------------------------------------------------------------------
 Update on repository  (cost=0.43..8.46 rows=0 width=0) (actual time=0.139..0.139 rows=0.00 loops=1)
   Buffers: shared hit=16 read=1 dirtied=2
   ->  Index Scan using repository_pkey on repository  (cost=0.43..8.46 rows=1 width=22) (actual time=0.046..0.052 rows=1.00 loops=1)
         Index Cond: (id = 123)
         Index Searches: 1
         Buffers: shared hit=6
 Planning Time: 0.123 ms
 Execution Time: 0.168 ms
(8 rows)

ROLLBACK

```

https://explain.dalibo.com/plan/4afd18d8d2b7cb9d

# ADD TICKET

projetoabd=> EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO ticket (repository_id, ticket_id, created_by, type, status, opened_at, closed_at, title, data)
SELECT 123, 
       (SELECT COALESCE(MAX(ticket_id) + 1, 1) FROM ticket WHERE repository_id = 123),
       'user1',
       'bug',
       'open',
       now(),
       NULL,
       'Example ticket',
       '{"info":"test"}'::jsonb;
                                                                              QUERY PLAN                                                                               
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Insert on ticket  (cost=0.54..0.56 rows=0 width=0) (actual time=0.167..0.168 rows=0.00 loops=1)
   Buffers: shared hit=3 read=8 dirtied=3
   InitPlan 2
     ->  Result  (cost=0.53..0.54 rows=1 width=4) (actual time=0.043..0.044 rows=1.00 loops=1)
           Buffers: shared read=3
           InitPlan 1
             ->  Limit  (cost=0.43..0.53 rows=1 width=4) (actual time=0.042..0.042 rows=0.00 loops=1)
                   Buffers: shared read=3
                   ->  Index Only Scan Backward using ticket_pkey on ticket ticket_1  (cost=0.43..10.20 rows=101 width=4) (actual time=0.041..0.041 rows=0.00 loops=1)
                         Index Cond: (repository_id = 123)
                         Heap Fetches: 0
                         Index Searches: 1
                         Buffers: shared read=3
   ->  Result  (cost=0.00..0.01 rows=1 width=184) (actual time=0.050..0.050 rows=1.00 loops=1)
         Buffers: shared read=3
 Planning:
   Buffers: shared hit=37 read=10
 Planning Time: 1.044 ms
 Execution Time: 0.205 ms
(19 rows)


https://explain.dalibo.com/plan/3fd95b1c13e369be#plan

# Ideias

eu apliquei o q esta marcado com ✅

### addticket ❌

este indice fez pouca diferenca acho....
BEGIN;

CREATE INDEX idx_ticket_repo_ticketid ON ticket(repository_id, ticket_id DESC); ❌

COMMIT;
BEGIN
CREATE INDEX
COMMIT
projetoabd=> EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO ticket (repository_id, ticket_id, created_by, type, status, opened_at, closed_at, title, data)
SELECT 123,                                                                    
       (SELECT COALESCE(MAX(ticket_id) + 1, 1) FROM ticket WHERE repository_id = 123),
       'user1',
       'bug',
       'open',
       now(),
       NULL,
       'Example ticket',
       '{"info":"test"}'::jsonb;
                                                                                QUERY PLAN                                                                                 
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Insert on ticket  (cost=0.54..0.56 rows=0 width=0) (actual time=0.109..0.110 rows=0.00 loops=1)
   Buffers: shared hit=12 read=4 dirtied=4
   InitPlan 2
     ->  Result  (cost=0.53..0.54 rows=1 width=4) (actual time=0.043..0.043 rows=1.00 loops=1)
           Buffers: shared hit=2 read=3
           InitPlan 1
             ->  Limit  (cost=0.43..0.53 rows=1 width=4) (actual time=0.040..0.041 rows=1.00 loops=1)
                   Buffers: shared hit=2 read=3
                   ->  Index Only Scan using idx_ticket_repo_ticketid on ticket ticket_1  (cost=0.43..10.20 rows=101 width=4) (actual time=0.039..0.039 rows=1.00 loops=1)
                         Index Cond: (repository_id = 123)
                         Heap Fetches: 1
                         Index Searches: 1
                         Buffers: shared hit=2 read=3
   ->  Result  (cost=0.00..0.01 rows=1 width=184) (actual time=0.047..0.047 rows=1.00 loops=1)
         Buffers: shared hit=2 read=3
 Planning:
   Buffers: shared hit=19 read=1
 Planning Time: 0.350 ms
 Execution Time: 0.143 ms
(19 rows)



https://explain.dalibo.com/plan/ec8ggfeaah654414

Tentei Criar uma Mat. View com o ticket de maior id de cada repositório, para em vez de a query ter de consultar toda a tabela para descobrir o maior ticket id de um determinado repositório, bastasse consultar a Mat. View. Vou por aqui o que eu fiz, pode não estar feito da melhor maneira:

Query original:
insert into ticket (repository_id, ticket_id, created_by, type, status, opened_at, closed_at, title, data)
            select 528,
                (select coalesce(max(ticket_id) + 1, 1) from ticket where repository_id = 528),
                'april8689', 'pull_request', 'open', now(), null, 'teste', 'Também_Teste';

Mat. View:
Create Materialized View maxTicketIdPerRepo AS
projetoabd-> SELECT
    repository_id,
    MAX(ticket_id) AS max_ticket_id
FROM ticket
GROUP BY repository_id;

Query que utilizasse a Mat View:
INSERT INTO ticket (repository_id, ticket_id, created_by, type, status, opened_at, closed_at, title, data)
SELECT 528,
        (SELECT COALESCE(MAX(max_ticket_id) + 1, 1) FROM maxTicketIdPerRepo WHERE repository_id = 528),
        'april8689', 'pull_request', 'open', now(), null, 'teste', 'Também_Teste';

https://explain.dalibo.com/plan/9eccd1b923469bce


### getRepositoriesByLanguage

table **repository_languages**
seq scan -> index scan ❌❌ (este index é inutil)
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
