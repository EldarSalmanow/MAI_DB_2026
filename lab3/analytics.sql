-- 1.1 Рейтинг мероприятий внутри каждого организатора по среднему чеку
WITH event_stats AS (
    SELECT
        companies.id                 AS company_id,
        companies.name               AS company_name,
        events.id                    AS event_id,
        events.name                  AS event_name,
        COUNT(tickets.id)            AS tickets_count,
        ROUND(AVG(tickets.price), 2) AS avg_ticket_price
    FROM
        events
    JOIN
        companies ON companies.id = events.company_id
    LEFT JOIN
        categories ON categories.event_id = events.id
    LEFT JOIN
        tickets ON tickets.category_id = categories.id
    GROUP BY
        companies.id, companies.name, events.id, events.name
)
SELECT
    company_id,
    company_name,
    event_id,
    event_name,
    tickets_count,
    avg_ticket_price,
    CASE
        WHEN tickets_count > 0 THEN DENSE_RANK() OVER (
            PARTITION BY company_id
            ORDER BY avg_ticket_price DESC NULLS LAST
        )
    END AS event_rank
FROM
    event_stats
ORDER BY
    company_id, event_rank NULLS LAST, event_id;


-- 1.2 Интервалы между началами последовательных мероприятий организатора
SELECT
    companies.id      AS company_id,
    companies.name    AS company_name,
    events.id         AS event_id,
    events.name       AS event_name,
    events.start_date AS event_start_date,
    LAG(events.id) OVER (
        PARTITION BY events.company_id
        ORDER BY events.start_date, events.id
    )                 AS previous_event_id,
    LAG(events.start_date) OVER (
        PARTITION BY events.company_id
        ORDER BY events.start_date, events.id
    )                 AS previous_start_date,
    events.start_date - LAG(events.start_date) OVER (
        PARTITION BY events.company_id
        ORDER BY events.start_date, events.id
    )                 AS interval_since_previous
FROM
    events
JOIN
    companies ON companies.id = events.company_id
ORDER BY
    companies.id, events.start_date, events.id;


-- 1.3 Вклад каждого билета в общую сумму покупок пользователя
SELECT
    tickets.id    AS ticket_id,
    users.id      AS user_id,
    users.name    AS user_name,
    users.email   AS user_email,
    events.name   AS event_name,
    tickets.price AS ticket_price,
    SUM(tickets.price) OVER (
        PARTITION BY tickets.user_id
    )             AS user_total,
    ROUND(
        100.0 * tickets.price / NULLIF(SUM(tickets.price) OVER (
            PARTITION BY tickets.user_id
        ), 0),
        2
    )             AS contribution_percent
FROM
    tickets
JOIN
    users ON users.id = tickets.user_id
JOIN
    categories ON categories.id = tickets.category_id
JOIN
    events ON events.id = categories.event_id
ORDER BY
    users.id, tickets.id;
