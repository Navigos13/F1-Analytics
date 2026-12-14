CREATE OR REPLACE VIEW f1.v_race_performance AS

SELECT
    r.id AS race_id,
    r.year AS season,
    r.round AS race_round,
    r.date AS race_date,
    r.official_name AS race_name,

    ci.id AS circuit_id,
    ci.name AS circuit_name,
    ci.country_id AS circuit_country,
    r.circuit_type,
    r.course_length AS circuit_length,

    d.id AS driver_id,
    d.full_name AS driver_name,
    d.nationality_country_id AS nationality,

    c.id AS constructor_id,
    c.name AS constructor_name,

    rr.grid_position_number AS grid_position,
    rr.qualification_position_number
        AS qualifying_position,
    rr.position_number AS finishing_position,
    rr.position_text AS race_status,

    rr.positions_gained AS source_positions_gained,

    rr.points,
    rr.laps AS laps_completed,
    r.laps AS race_laps,
    rr.reason_retired,
    rr.pit_stops,
    rr.fastest_lap,
    rr.driver_of_the_day,

    CASE
        WHEN rr.position_number = 1 THEN 1
        ELSE 0
    END AS is_win,

    CASE
        WHEN rr.position_number BETWEEN 1 AND 3
        THEN 1
        ELSE 0
    END AS is_podium,

    CASE
        WHEN rr.position_number IS NOT NULL
        THEN 1
        ELSE 0
    END AS has_numeric_finish,

    CASE
        WHEN rr.grid_position_number > 0
         AND rr.position_number > 0
        THEN rr.grid_position_number
             - rr.position_number
        ELSE NULL
    END AS positions_gained,

    CASE
        WHEN rr.grid_position_number > 0
         AND rr.position_number > 0
        THEN 1
        ELSE 0
    END AS valid_position_pair

FROM f1.race_results rr

JOIN f1.races r
    ON rr.race_id = r.id

JOIN f1.drivers d
    ON rr.driver_id = d.id

JOIN f1.constructors c
    ON rr.constructor_id = c.id

JOIN f1.circuits ci
    ON r.circuit_id = ci.id

WHERE r.year BETWEEN 2010 AND 2025;


--validating the view created above
SELECT COUNT(*) AS total_records
FROM f1.v_race_performance;



SELECT
    COUNT(*) AS compared_records,

    COUNT(*) FILTER (
        WHERE positions_gained
            = source_positions_gained
    ) AS matching_records,

    COUNT(*) FILTER (
        WHERE positions_gained
            <> source_positions_gained
    ) AS mismatching_records

FROM f1.v_race_performance

WHERE positions_gained IS NOT NULL
  AND source_positions_gained IS NOT NULL;


--BQ05, view

CREATE OR REPLACE VIEW f1.v_teammate_comparison AS

SELECT
    a.race_id,
    a.season,
    a.constructor_id,
    a.constructor_name,

    a.driver_id,
    a.driver_name,

    b.driver_id AS teammate_id,
    b.driver_name AS teammate_name,

    a.grid_position,
    b.grid_position AS teammate_grid_position,

    a.finishing_position,
    b.finishing_position AS teammate_finishing_position,

    b.finishing_position - a.finishing_position
        AS finishing_position_advantage,

    CASE
        WHEN a.finishing_position < b.finishing_position
        THEN 1
        ELSE 0
    END AS beat_teammate,

    CASE
        WHEN a.finishing_position = b.finishing_position
        THEN 1
        ELSE 0
    END AS tied_teammate,

    CASE
        WHEN a.grid_position > 0
         AND b.grid_position > 0
        THEN b.grid_position - a.grid_position
    END AS grid_position_advantage

FROM f1.v_race_performance a

JOIN f1.v_race_performance b
    ON a.race_id = b.race_id
    AND a.constructor_id = b.constructor_id
    AND a.driver_id <> b.driver_id

WHERE a.finishing_position > 0
  AND b.finishing_position > 0;