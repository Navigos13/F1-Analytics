--Positional deviation

WITH circuit_performance AS (
    SELECT
        circuit_id,
        circuit_name,
        circuit_country,
        COUNT(DISTINCT race_id) AS races,
        COUNT(*) AS eligible_results,
        AVG(ABS(positions_gained)) AS avg_absolute_change,
        STDDEV_SAMP(positions_gained) AS position_change_stddev,
        COUNT(*) FILTER (
            WHERE ABS(positions_gained) >= 5
        ) AS major_position_changes,
        COUNT(*) FILTER (
            WHERE positions_gained = 0
        ) AS unchanged_results

    FROM f1.v_race_performance
    WHERE valid_position_pair = 1

    GROUP BY circuit_id, circuit_name, circuit_country

    HAVING COUNT(DISTINCT race_id) >= 3
       AND COUNT(*) >= 50
)

SELECT
    DENSE_RANK() OVER (
        ORDER BY avg_absolute_change DESC
    ) AS circuit_rank,
    circuit_name,
    circuit_country,
    races,
    eligible_results,
    ROUND(avg_absolute_change, 2) AS avg_absolute_change,
    ROUND(position_change_stddev, 2) AS position_change_stddev,
    ROUND(
        100.0 * major_position_changes / eligible_results, 2
    ) AS major_change_pct,
    ROUND(
        100.0 * unchanged_results / eligible_results, 2
    ) AS unchanged_position_pct

FROM circuit_performance
ORDER BY circuit_rank;


--Best circuits for midfielders

SELECT
    circuit_id,
    circuit_name,
    COUNT(DISTINCT race_id) AS races,
    COUNT(*) AS midfield_results,
    ROUND(AVG(positions_gained), 2) AS avg_positions_gained,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE positions_gained > 0
        ) / COUNT(*), 2
    ) AS improvement_rate_pct,
    ROUND(
        100.0 * SUM(is_podium) / COUNT(*), 2
    ) AS podium_conversion_pct

FROM f1.v_race_performance

WHERE valid_position_pair = 1
  AND grid_position BETWEEN 7 AND 15

GROUP BY circuit_id, circuit_name
HAVING COUNT(*) >= 20

ORDER BY avg_positions_gained DESC;



--Budhh International Circuit Analysis, Special
SELECT
    season,
    race_name,
    COUNT(*) AS race_entries,
    SUM(valid_position_pair) AS eligible_results,
    MAX(driver_name) FILTER (
        WHERE is_win = 1
    ) AS race_winner,
    ROUND(
        AVG(ABS(positions_gained)), 2
    ) AS avg_absolute_change,
    MAX(positions_gained) AS highest_positions_gained,
    SUM(pit_stops) AS reported_total_pit_stops

FROM f1.v_race_performance

WHERE circuit_name ILIKE '%buddh%'

GROUP BY season, race_name
ORDER BY season;
