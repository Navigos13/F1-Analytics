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