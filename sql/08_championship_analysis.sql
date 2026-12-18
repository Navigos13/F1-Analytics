--BQ10
--We understand the championship table first

SELECT
    r.year,
    r.round,
    d.name AS driver_name,
    ds.position_number,
    ds.points

FROM f1.driver_standings ds

JOIN f1.races r
    ON ds.race_id = r.id

JOIN f1.drivers d
    ON ds.driver_id = d.id

WHERE r.year = 2025

ORDER BY r.round, ds.position_number;



--Driver championship competition analysis

WITH final_races AS (

    SELECT
        id AS race_id,
        year AS season,

        ROW_NUMBER() OVER (
            PARTITION BY year
            ORDER BY round DESC
        ) AS race_rank

    FROM f1.races

    WHERE year BETWEEN 2010 AND 2025

),

final_standings AS (

    SELECT
        fr.season,
        ds.position_number,
        d.name AS driver_name,
        ds.points

    FROM final_races fr

    JOIN f1.driver_standings ds
        ON fr.race_id = ds.race_id

    JOIN f1.drivers d
        ON ds.driver_id = d.id

    WHERE fr.race_rank = 1
      AND ds.position_number IN (1, 2)

),

championship_results AS (

    SELECT
        season,

        MAX(driver_name) FILTER (
            WHERE position_number = 1
        ) AS champion,

        MAX(points) FILTER (
            WHERE position_number = 1
        ) AS champion_points,

        MAX(driver_name) FILTER (
            WHERE position_number = 2
        ) AS runner_up,

        MAX(points) FILTER (
            WHERE position_number = 2
        ) AS runner_up_points

    FROM final_standings

    GROUP BY season

    HAVING COUNT(*) = 2
       AND COUNT(DISTINCT position_number) = 2
       AND COUNT(points) = 2

)

SELECT
    *,
    champion_points - runner_up_points
        AS championship_margin,

    ROUND(
        100.0 * (champion_points - runner_up_points)
        / NULLIF(champion_points, 0),
        2
    ) AS relative_margin_pct

FROM championship_results

ORDER BY relative_margin_pct;



--Constructor championship competition analysis

WITH final_races AS (

    SELECT
        id AS race_id,
        year AS season,

        ROW_NUMBER() OVER (
            PARTITION BY year
            ORDER BY round DESC
        ) AS race_rank

    FROM f1.races

    WHERE year BETWEEN 2010 AND 2025

),

championship_results AS (

    SELECT
        fr.season,

        MAX(c.name) FILTER (
            WHERE cs.position_number = 1
        ) AS champion,

        MAX(cs.points) FILTER (
            WHERE cs.position_number = 1
        ) AS champion_points,

        MAX(c.name) FILTER (
            WHERE cs.position_number = 2
        ) AS runner_up,

        MAX(cs.points) FILTER (
            WHERE cs.position_number = 2
        ) AS runner_up_points

    FROM final_races fr

    JOIN f1.constructor_standings cs
        ON fr.race_id = cs.race_id

    JOIN f1.constructors c
        ON cs.constructor_id = c.id

    WHERE fr.race_rank = 1
      AND cs.position_number IN (1, 2)

    GROUP BY fr.season

    HAVING COUNT(*) = 2
       AND COUNT(DISTINCT cs.position_number) = 2
       AND COUNT(cs.points) = 2

)

SELECT
    *,
    champion_points - runner_up_points
        AS championship_margin,

    ROUND(
        100.0 * (champion_points - runner_up_points)
        / NULLIF(champion_points, 0),
        2
    ) AS relative_margin_pct

FROM championship_results

ORDER BY relative_margin_pct;