create database analysis;
use analysis;
select * from funnel_events_sample;
select step, COUNT(DISTINCT user_id) AS users from funnel_events_sample
group by step;

WITH stage_counts AS (
    SELECT
        step,
        COUNT(DISTINCT user_id) AS users,
        CASE
            WHEN step = 'visited_site' THEN 1
            WHEN step = 'signup_started' THEN 2
            WHEN step = 'details_filled' THEN 3
            WHEN step = 'email_verified' THEN 4
            WHEN step = 'purchase_completed' THEN 5
        END AS stage_order
    FROM funnel_events_sample
    GROUP BY step
)

SELECT
    step,
    users,
    ROUND(
        (users * 100.0) /
        LAG(users) OVER (ORDER BY stage_order),
        2
    ) AS conversion_rate
FROM stage_counts
ORDER BY stage_order;

#Drop_off
WITH stage_counts AS (
    SELECT
        step,
        COUNT(DISTINCT user_id) AS users,
        CASE
            WHEN step = 'visited_site' THEN 1
            WHEN step = 'signup_started' THEN 2
            WHEN step = 'details_filled' THEN 3
            WHEN step = 'email_verified' THEN 4
            WHEN step = 'purchase_completed' THEN 5
        END AS stage_order
    FROM funnel_events_sample
    GROUP BY step
)

SELECT
    step,
    users,
    ROUND(
        100 -
        ((users * 100.0) /
        LAG(users) OVER (ORDER BY stage_order)),
        2
    ) AS drop_off_rate
FROM stage_counts
ORDER BY stage_order;

SELECT DISTINCT
user_id,
step,
timestamp
FROM funnel_events_sample;

SELECT
user_id,
step,
timestamp,
LEAD(timestamp) OVER
(PARTITION BY user_id ORDER BY timestamp) AS next_stage_time
FROM funnel_events_sample;