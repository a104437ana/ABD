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