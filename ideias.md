# Ideias

eu apliquei os 3 indices marcados com ✅
(mas dps temos d testar um d cada vez pa ver se vale a pena todos)

### getRepositoriesByLanguage

table **repository_languages**
seq scan -> index scan ✅
```
CREATE INDEX idx_repo_lang_lang_repo
ON repository_languages (language_id, repository_id);
```
table **repository**
seq scan + sort -> index scan ✅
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
```
CREATE INDEX idx_repository_owner ON repository(owner);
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
