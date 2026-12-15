-- 2.1
SELECT ticket_id, user_name, category_name, ticket_price, current_category_price
FROM v_ticket_registry
WHERE event_name = 'Рок-фестиваль';

UPDATE categories
SET price = 5000.00
WHERE name = 'VIP-ложа'
  AND event_id = (SELECT id FROM events WHERE name = 'Рок-фестиваль');

SELECT ticket_id, user_name, category_name, ticket_price, current_category_price
FROM v_ticket_registry
WHERE event_name = 'Рок-фестиваль';


-- 2.2
SELECT company_name,
       event_name,
       tickets_count,
       avg_ticket_price,
       tickets_count * avg_ticket_price AS total_revenue,
       event_rank
FROM v_event_ticket_ranking
WHERE event_rank = 1
ORDER BY company_name, event_name;


-- 2.3
SELECT * FROM v_paid_categories ORDER BY id;

UPDATE v_paid_categories
SET price = 1800.00
WHERE name = 'Стандарт';

-- ERROR: new row violates check option for view "paid_categories"
UPDATE v_paid_categories
SET price = 0.00
WHERE name = 'Стандарт';

-- ERROR: new row violates check option for view "paid_categories"
INSERT INTO v_paid_categories (name, price, event_id)
VALUES ('Бесплатный вход', 0.00, (SELECT id FROM events WHERE name = 'Гамлет'));


-- 3 и 4
SELECT * FROM mv_company_monthly_sales ORDER BY company_id, event_month;

INSERT INTO tickets (user_id, price, category_id)
VALUES (
        (SELECT id FROM users WHERE email = 'ivan@mail.ru'),
        1000.00,
        (SELECT id FROM categories WHERE name = 'Базовая' AND event_id = (SELECT id FROM events WHERE name = 'Симфония без продаж'))
);

SELECT * FROM mv_company_monthly_sales ORDER BY company_id, event_month;

REFRESH MATERIALIZED VIEW CONCURRENTLY mv_company_monthly_sales;
SELECT * FROM mv_company_monthly_sales ORDER BY company_id, event_month;
