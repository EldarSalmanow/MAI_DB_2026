-- DROP VIEW v_ticket_registry;
-- DROP VIEW v_event_ticket_ranking;
-- DROP VIEW v_paid_categories;
-- DROP MATERIALIZED VIEW mv_company_monthly_sales;

BEGIN;

-- 2.1 Реестр билетов для оператора: покупатель, мероприятие, категория и площадка
CREATE OR REPLACE VIEW v_ticket_registry AS
SELECT
    tickets.id        AS ticket_id,
    users.id          AS user_id,
    users.name        AS user_name,
    users.email       AS user_email,
    events.id         AS event_id,
    events.name       AS event_name,
    events.start_date AS event_start_date,
    events.end_date   AS event_end_date,
    categories.name   AS category_name,
    tickets.price     AS ticket_price,
    categories.price  AS current_category_price,
    companies.name    AS company_name,
    locations.name    AS location_name,
    locations.address AS location_address
FROM
    tickets
JOIN
    users ON users.id = tickets.user_id
JOIN
    categories ON categories.id = tickets.category_id
JOIN
    events ON events.id = categories.event_id
JOIN
    companies ON companies.id = events.company_id
JOIN
    locations ON locations.id = events.location_id;

-- 2.2 Аналитическое представление на основе запроса 1.1
CREATE OR REPLACE VIEW v_event_ticket_ranking AS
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
FROM event_stats;

-- 2.3 Редактирование платных категорий
CREATE OR REPLACE VIEW v_paid_categories AS
SELECT
    id,
    name,
    price,
    event_id
FROM
    categories
WHERE
    price > 0
WITH CHECK OPTION;

COMMIT;


BEGIN;

-- 3 Ежемесячная статистика организаторов по месяцу проведения мероприятий
CREATE MATERIALIZED VIEW mv_company_monthly_sales AS
SELECT
    companies.id                                                                AS company_id,
    companies.name                                                              AS company_name,
    DATE_TRUNC('month', events.start_date)::DATE                                AS event_month,
    COUNT(DISTINCT events.id)                                                   AS events_count,
    COUNT(tickets.id)                                                           AS tickets_count,
    COALESCE(SUM(tickets.price), 0.00)                                          AS revenue,
    ROUND(COALESCE(SUM(tickets.price), 0.00) / NULLIF(COUNT(tickets.id), 0), 2) AS avg_ticket_price
FROM
    events
JOIN
    companies ON companies.id = events.company_id
LEFT JOIN
    categories ON categories.event_id = events.id
LEFT JOIN
    tickets ON tickets.category_id = categories.id
GROUP BY
    companies.id, companies.name, DATE_TRUNC('month', events.start_date)::DATE
WITH DATA;

CREATE UNIQUE INDEX mv_company_monthly_sales_company_month_idx
ON mv_company_monthly_sales(company_id, event_month);

COMMIT;

-- 4 Управление актуальностью данных:
-- Отчёт ежемесячный, поэтому частое обновление точно не нужно.
-- Можно обновлять примерно ~24 часа, например.

-- REFRESH MATERIALIZED VIEW CONCURRENTLY company_monthly_sales;
