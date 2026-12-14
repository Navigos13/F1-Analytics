--Query to analyze the relationship between grid position and finishing position for each season, including the number of observations, correlation coefficient, and average absolute position change.

SELECT
    season,

    COUNT(*) AS observations,

    ROUND(
        CORR(
            grid_position::DOUBLE PRECISION,
            finishing_position::DOUBLE PRECISION
        )::NUMERIC,
        4
    ) AS grid_finish_correlation,

    ROUND(
        AVG(ABS(positions_gained)),
        2
    ) AS avg_absolute_position_change

FROM f1.v_race_performance

WHERE valid_position_pair = 1

GROUP BY season
ORDER BY season;


WITH driver_performance AS (

    SELECT
        driver_id,
        driver_name,

        COUNT(*) AS eligible_race_results,

        SUM(positions_gained)
            AS total_positions_gained,

        AVG(positions_gained)
            AS avg_positions_gained,

        STDDEV_SAMP(positions_gained)
            AS position_gain_stddev,

        COUNT(*) FILTER (
            WHERE positions_gained > 0
        ) AS improved_results

    FROM f1.v_race_performance

    WHERE valid_position_pair = 1

    GROUP BY driver_id, driver_name

    HAVING COUNT(*) >= 50
)


--query to rank drivers based on their average positions gained per race, 
--considering only those with at least 50 eligible race results. 
--The output includes the driver's rank, name, total eligible race results, 
--total positions gained, average positions gained, standard deviation of position gains, 
--and improvement rate percentage.

SELECT
    DENSE_RANK() OVER (
        ORDER BY avg_positions_gained DESC
    ) AS driver_rank,

    driver_name,
    eligible_race_results,
    total_positions_gained,

    ROUND(avg_positions_gained, 2)
        AS avg_positions_gained,

    ROUND(position_gain_stddev, 2)
        AS position_gain_stddev,

    ROUND(
        100.0 * improved_results
        / eligible_race_results,
        2
    ) AS improvement_rate_pct

FROM driver_performance

ORDER BY driver_rank, driver_name

LIMIT 20;



--query to analyze the relationship between grid position and finishing position for each season, including the number of observations, correlation coefficient, and average absolute position change.

SELECT
    grid_position,

    COUNT(*) AS race_entries,

    SUM(is_win) AS total_wins,

    SUM(is_podium) AS total_podiums,

    ROUND(
        100.0 * SUM(is_win) / COUNT(*),
        2
    ) AS win_rate_pct,

    ROUND(
        100.0 * SUM(is_podium) / COUNT(*),
        2
    ) AS podium_rate_pct

FROM f1.v_race_performance

WHERE grid_position BETWEEN 1 AND 20

GROUP BY grid_position
ORDER BY grid_position;


--Continuation over seasons
WITH seasonal_conversion AS (

    SELECT
        season,

        COUNT(*) AS p1_entries,

        SUM(is_win) AS wins_from_p1,

        ROUND(
            100.0 * SUM(is_win) / COUNT(*),
            2
        ) AS p1_win_rate

    FROM f1.v_race_performance

    WHERE grid_position = 1

    GROUP BY season
)

SELECT
    season,
    p1_entries,
    wins_from_p1,
    p1_win_rate,

    LAG(p1_win_rate) OVER (
        ORDER BY season
    ) AS previous_season_rate,

    p1_win_rate - LAG(p1_win_rate) OVER (
        ORDER BY season
    ) AS yoy_change_pp,

    ROUND(
        AVG(p1_win_rate) OVER (
            ORDER BY season
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS rolling_3_season_avg

FROM seasonal_conversion
ORDER BY season;



--BQ5, Driver H2H comparisons
WITH teammate_performance AS (

    SELECT
        driver_id,
        driver_name,

        COUNT(*) AS comparisons,

        SUM(beat_teammate) AS head_to_head_wins,

        COUNT(*) 
            - SUM(beat_teammate)
            - SUM(tied_teammate)
            AS head_to_head_losses,

        SUM(tied_teammate) AS head_to_head_ties,

        AVG(finishing_position_advantage)
            AS avg_finishing_advantage

    FROM f1.v_teammate_comparison

    GROUP BY driver_id, driver_name

    HAVING COUNT(*) >= 50

)

SELECT
    DENSE_RANK() OVER (
        ORDER BY
            100.0 * head_to_head_wins / comparisons DESC
    ) AS driver_rank,

    driver_name,
    comparisons,
    head_to_head_wins,
    head_to_head_losses,
    head_to_head_ties,

    ROUND(
        100.0 * head_to_head_wins / comparisons,
        2
    ) AS teammate_win_rate_pct,

    ROUND(avg_finishing_advantage, 2)
        AS avg_finishing_advantage

FROM teammate_performance

ORDER BY driver_rank, driver_name;



--BQ5, specific Teammate Comparison/Rivalries
SELECT
    driver_name,
    teammate_name,
    constructor_name,

    MIN(season) AS first_compared_season,
    MAX(season) AS last_compared_season,

    COUNT(*) AS comparisons,

    SUM(beat_teammate) AS wins,

    COUNT(*) - SUM(beat_teammate)
        - SUM(tied_teammate) AS losses,

    SUM(tied_teammate) AS ties,

    ROUND(
        100.0 * SUM(beat_teammate) / COUNT(*),
        2
    ) AS win_rate_pct,

    ROUND(
        AVG(finishing_position_advantage),
        2
    ) AS avg_finishing_advantage

FROM f1.v_teammate_comparison

GROUP BY
    driver_id,
    driver_name,
    teammate_id,
    teammate_name,
    constructor_id,
    constructor_name

HAVING COUNT(*) >= 15

ORDER BY win_rate_pct DESC, comparisons DESC;