--Constructors and their pit stops
--Rankings

WITH constructor_pit_performance AS (

    SELECT
        constructor_id,
        constructor_name,

        COUNT(*) AS total_pit_stops,

        AVG(pit_stop_seconds)
            AS avg_pit_stop_seconds,

        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY pit_stop_seconds
        ) AS median_pit_stop_seconds,

        PERCENTILE_CONT(0.9) WITHIN GROUP (
            ORDER BY pit_stop_seconds
        ) AS p90_pit_stop_seconds,

        MIN(pit_stop_seconds)
            AS fastest_recorded_stop,

        STDDEV_SAMP(pit_stop_seconds)
            AS pit_stop_stddev

    FROM f1.v_pit_stop_performance

    WHERE pit_stop_seconds > 0

    GROUP BY constructor_id, constructor_name

    HAVING COUNT(*) >= 100
)

SELECT
    DENSE_RANK() OVER (
        ORDER BY median_pit_stop_seconds
    ) AS constructor_rank,

    constructor_name,
    total_pit_stops,

    ROUND(avg_pit_stop_seconds, 3)
        AS avg_seconds,

    ROUND(median_pit_stop_seconds::NUMERIC, 3)
        AS median_seconds,

    ROUND(p90_pit_stop_seconds::NUMERIC, 3)
        AS p90_seconds,

    ROUND(fastest_recorded_stop, 3)
        AS fastest_stop_seconds,

    ROUND(pit_stop_stddev, 3)
        AS std_dev_seconds

FROM constructor_pit_performance
ORDER BY constructor_rank;



--Trends by season

SELECT
    season,
    constructor_id,
    constructor_name,

    COUNT(*) AS total_stops,

    ROUND(
        AVG(pit_stop_seconds), 3
    ) AS avg_seconds,

    ROUND(
        (
            PERCENTILE_CONT(0.5) WITHIN GROUP (
                ORDER BY pit_stop_seconds
            )
        )::NUMERIC, 3
    ) AS median_seconds

FROM f1.v_pit_stop_performance

WHERE pit_stop_seconds > 0

GROUP BY
    season,
    constructor_id,
    constructor_name

ORDER BY season, median_seconds;



--Relation Between pit stop performance and race results

SELECT
    COUNT(*) AS observations,

    ROUND(
        CORR(
            median_pit_delta_seconds,
            positions_gained
        )::NUMERIC, 4
    ) AS pit_speed_position_gain_corr,

    ROUND(
        CORR(
            median_pit_delta_seconds,
            finishing_position
        )::NUMERIC, 4
    ) AS pit_speed_finish_corr,

    ROUND(
        CORR(
            timed_stop_count,
            positions_gained
        )::NUMERIC, 4
    ) AS stop_count_position_gain_corr,

    ROUND(
        CORR(
            total_pit_stop_seconds,
            finishing_position
        )::NUMERIC, 4
    ) AS total_pit_time_finish_corr

FROM f1.v_driver_race_strategy

WHERE valid_position_pair = 1
  AND timed_stop_count > 0;


-- Excluding stop exceeding 120 seconds

WITH eligible AS (

    SELECT *
    FROM f1.v_driver_race_strategy

    WHERE valid_position_pair = 1
      AND timed_stop_count > 0

),

comparison AS (

    SELECT
        'All eligible results' AS analysis_type,
        *
    FROM eligible

    UNION ALL

    SELECT
        'No stops over 120 seconds' AS analysis_type,
        *
    FROM eligible
    WHERE longest_pit_stop_seconds <= 120

)

SELECT
    analysis_type,

    COUNT(*) AS observations,

    ROUND(
        CORR(
            median_pit_delta_seconds,
            positions_gained
        )::NUMERIC, 4
    ) AS position_gain_corr,

    ROUND(
        CORR(
            median_pit_delta_seconds,
            finishing_position
        )::NUMERIC, 4
    ) AS finishing_position_corr

FROM comparison

GROUP BY analysis_type;


--Account for starting grid positions

WITH grid_groups AS (

    SELECT
        *,

        CASE
            WHEN grid_position BETWEEN 1 AND 6
                THEN '01 - Front runners'

            WHEN grid_position BETWEEN 7 AND 15
                THEN '02 - Midfield'

            ELSE '03 - Backmarkers'

        END AS grid_group

    FROM f1.v_driver_race_strategy

    WHERE valid_position_pair = 1
      AND timed_stop_count > 0

)

SELECT
    grid_group,
    COUNT(*) AS observations,

    ROUND(AVG(positions_gained), 2)
        AS avg_positions_gained,

    ROUND(
        CORR(
            median_pit_delta_seconds,
            positions_gained
        )::NUMERIC, 4
    ) AS pit_performance_correlation

FROM grid_groups

GROUP BY grid_group
ORDER BY grid_group;