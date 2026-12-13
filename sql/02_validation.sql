--what are the race outcomes?

SELECT
    rr.position_text,
    COUNT(*) AS total_entries,
    COUNT(rr.position_number) AS numeric_finishes,
    COUNT(rr.points) AS recorded_points,
    COUNT(rr.reason_retired) AS retirement_reasons
FROM f1.race_results rr
JOIN f1.races r
    ON rr.race_id = r.id
WHERE r.year BETWEEN 2010 AND 2025
GROUP BY rr.position_text
ORDER BY total_entries DESC;


--checking missing points data by season

SELECT
    r.year,
    COUNT(*) AS race_entries,

    COUNT(*) FILTER (
        WHERE rr.points IS NULL
    ) AS missing_points,

    COUNT(*) FILTER (
        WHERE rr.points = 0
    ) AS explicit_zero_points,

    COUNT(*) FILTER (
        WHERE rr.points > 0
    ) AS positive_points,

    SUM(rr.points) AS recorded_total_points

FROM f1.race_results rr
JOIN f1.races r
    ON rr.race_id = r.id

WHERE r.year BETWEEN 2010 AND 2025
GROUP BY r.year
ORDER BY r.year;


--verify coverage of pit stop by season

SELECT
    r.year,
    COUNT(DISTINCT r.id) AS total_races,

    COUNT(DISTINCT ps.race_id)
        AS races_with_pit_stop_data,

    COUNT(ps.race_id) AS recorded_pit_stops,

    ROUND(
        100.0 * COUNT(DISTINCT ps.race_id)
        / NULLIF(COUNT(DISTINCT r.id), 0),
        2
    ) AS race_coverage_pct

FROM f1.races r
LEFT JOIN f1.pit_stops ps
    ON r.id = ps.race_id

WHERE r.year BETWEEN 2010 AND 2025
GROUP BY r.year
ORDER BY r.year;