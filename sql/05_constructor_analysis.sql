WITH constructor_performance AS (

    SELECT
        season,
        constructor_id,
        constructor_name,

        COUNT(DISTINCT race_id) AS races_entered,

        SUM(is_win) AS wins,

        SUM(is_podium) AS podiums,

        SUM(points) AS recorded_points

    FROM f1.v_race_performance

    GROUP BY
        season,
        constructor_id,
        constructor_name

),

seasonal_dominance AS (

    SELECT
        *,

        ROUND(
            100.0 * wins
            / NULLIF(
                SUM(wins) OVER (PARTITION BY season),
                0
            ),
            2
        ) AS season_win_share_pct,

        DENSE_RANK() OVER (
            PARTITION BY season
            ORDER BY wins DESC
        ) AS constructor_rank

    FROM constructor_performance

)

SELECT *
FROM seasonal_dominance
ORDER BY season, constructor_rank;






WITH constructor_wins AS (

    SELECT
        season,
        constructor_name,
        SUM(is_win) AS wins

    FROM f1.v_race_performance

    GROUP BY season, constructor_name

),

ranked_constructors AS (

    SELECT
        *,

        SUM(wins) OVER (
            PARTITION BY season
        ) AS total_season_wins,

        DENSE_RANK() OVER (
            PARTITION BY season
            ORDER BY wins DESC
        ) AS constructor_rank

    FROM constructor_wins

)

SELECT
    season,
    constructor_name,
    wins,
    total_season_wins,

    ROUND(
        100.0 * wins
        / NULLIF(total_season_wins, 0),
        2
    ) AS dominance_pct

FROM ranked_constructors

WHERE constructor_rank = 1

ORDER BY season;


--BQ7, Constructor reliability

-- Validate race classification

SELECT
    race_status,
    COUNT(*) AS total_entries,
    COUNT(finishing_position) AS numeric_finishes,
    COUNT(reason_retired) AS recorded_retirement_reasons
FROM f1.v_race_performance
GROUP BY race_status
ORDER BY total_entries DESC;

--Constructors race-completion performance

WITH constructor_reliability AS (

    SELECT
        constructor_id,
        constructor_name,

        COUNT(*) AS eligible_entries,

        COUNT(*) FILTER (
            WHERE finishing_position > 0
        ) AS numeric_finishes,

        COUNT(*) FILTER (
            WHERE finishing_position IS NULL
              AND UPPER(TRIM(race_status)) = 'DNF'
        ) AS dnf_count

    FROM f1.v_race_performance

    WHERE finishing_position > 0
       OR UPPER(TRIM(race_status)) = 'DNF'

    GROUP BY constructor_id, constructor_name

    HAVING COUNT(*) >= 100
)

SELECT
    DENSE_RANK() OVER (
        ORDER BY
            100.0 * dnf_count / eligible_entries
    ) AS reliability_rank,

    constructor_name,
    eligible_entries,
    numeric_finishes,
    dnf_count,

    ROUND(
        100.0 * numeric_finishes / eligible_entries,
        2
    ) AS numeric_finish_rate_pct,

    ROUND(
        100.0 * dnf_count / eligible_entries,
        2
    ) AS dnf_rate_pct

FROM constructor_reliability
ORDER BY reliability_rank;


--Constructor reliability over time

SELECT
    season,
    constructor_id,
    constructor_name,

    COUNT(*) AS eligible_entries,

    COUNT(*) FILTER (
        WHERE finishing_position IS NULL
          AND UPPER(TRIM(race_status)) = 'DNF'
    ) AS dnf_count,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE finishing_position IS NULL
              AND UPPER(TRIM(race_status)) = 'DNF'
        ) / COUNT(*),
        2
    ) AS dnf_rate_pct

FROM f1.v_race_performance

WHERE finishing_position > 0
   OR UPPER(TRIM(race_status)) = 'DNF'

GROUP BY
    season,
    constructor_id,
    constructor_name

ORDER BY season, dnf_rate_pct;



--Constructor retirement causes investigation
SELECT
    reason_retired,
    COUNT(*) AS occurrences,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (),
        2
    ) AS share_of_recorded_reasons_pct

FROM f1.v_race_performance

WHERE reason_retired IS NOT NULL

GROUP BY reason_retired
ORDER BY occurrences DESC;