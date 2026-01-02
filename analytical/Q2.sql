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