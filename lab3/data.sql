BEGIN;

INSERT INTO users (email, password, name, age)
VALUES ('ivan@mail.ru', 'hash_ivan', 'Иван Петров', 28),
       ('maria@mail.ru', 'hash_maria', 'Мария Соколова', 24),
       ('alex@mail.ru', 'hash_alex', 'Алексей Смирнов', 19);

INSERT INTO locations (name, description, address)
VALUES ('Крокус Холл', 'Большая концертная площадка', 'Москва, ул. Ленина, 10'),
       ('Камерный театр', 'Уютная театральная сцена', 'Санкт-Петербург, Невский пр., 25');

INSERT INTO companies (name, description)
VALUES ('Арена Шоу', 'Организация крупных концертов и фестивалей'),
       ('Театр Сфера', 'Театральные постановки и камерные вечера');

INSERT INTO events (name, description, start_date, end_date, location_id, company_id)
VALUES (
           'Рок-фестиваль', 'Главный рок-концерт весны',
           '2025-05-01 19:00:00+03', '2025-05-01 23:00:00+03',
           (SELECT id FROM locations WHERE name = 'Крокус Холл'),
           (SELECT id FROM companies WHERE name = 'Арена Шоу')
       ),
       (
           'Джаз-вечер', 'Классический джаз вживую',
           '2025-05-10 19:00:00+03', '2025-05-10 21:30:00+03',
           (SELECT id FROM locations WHERE name = 'Крокус Холл'),
           (SELECT id FROM companies WHERE name = 'Арена Шоу')
       ),
       (
           'Большой стендап', 'Одинаковое время начала с Джаз-вечером для проверки порядка в 1.2',
           '2025-05-10 19:00:00+03', '2025-05-10 21:00:00+03',
           (SELECT id FROM locations WHERE name = 'Камерный театр'),
           (SELECT id FROM companies WHERE name = 'Арена Шоу')
       ),
       (
           'Симфония без продаж', 'Мероприятие, на которое ещё не куплено ни одного билета',
           '2025-06-05 20:00:00+03', '2025-06-05 22:00:00+03',
           (SELECT id FROM locations WHERE name = 'Крокус Холл'),
           (SELECT id FROM companies WHERE name = 'Арена Шоу')
       ),
       (
           'Гамлет', 'Драматический спектакль',
           '2025-05-15 18:00:00+03', '2025-05-15 21:00:00+03',
           (SELECT id FROM locations WHERE name = 'Камерный театр'),
           (SELECT id FROM companies WHERE name = 'Театр Сфера')
       ),
       (
           'Щелкунчик', 'Балет в двух действиях',
           '2025-06-20 19:00:00+03', '2025-06-20 21:30:00+03',
           (SELECT id FROM locations WHERE name = 'Камерный театр'),
           (SELECT id FROM companies WHERE name = 'Театр Сфера')
       );

INSERT INTO categories (name, price, event_id)
VALUES ('Фан-зона', 2000.00, (SELECT id FROM events WHERE name = 'Рок-фестиваль')),
       ('VIP-ложа', 4500.00, (SELECT id FROM events WHERE name = 'Рок-фестиваль')),
       ('Партер', 3000.00, (SELECT id FROM events WHERE name = 'Джаз-вечер')),
       ('Стандарт', 1500.00, (SELECT id FROM events WHERE name = 'Большой стендап')),
       ('Базовая', 1000.00, (SELECT id FROM events WHERE name = 'Симфония без продаж')),
       ('Бельэтаж', 2500.00, (SELECT id FROM events WHERE name = 'Гамлет')),
       ('Балкон', 1000.00, (SELECT id FROM events WHERE name = 'Щелкунчик')),
       ('Льготный', 0.00, (SELECT id FROM events WHERE name = 'Щелкунчик'));

INSERT INTO tickets (user_id, price, category_id)
VALUES
(
    (SELECT id FROM users WHERE email = 'ivan@mail.ru'),
    2000.00,
    (SELECT id FROM categories WHERE name = 'Фан-зона' AND event_id = (SELECT id FROM events WHERE name = 'Рок-фестиваль'))
),
(
    (SELECT id FROM users WHERE email = 'ivan@mail.ru'),
    4000.00,
    (SELECT id FROM categories WHERE name = 'VIP-ложа' AND event_id = (SELECT id FROM events WHERE name = 'Рок-фестиваль'))
),
(
    (SELECT id FROM users WHERE email = 'ivan@mail.ru'),
    2500.00,
    (SELECT id FROM categories WHERE name = 'Бельэтаж' AND event_id = (SELECT id FROM events WHERE name = 'Гамлет'))
),
(
    (SELECT id FROM users WHERE email = 'maria@mail.ru'),
    3000.00,
    (SELECT id FROM categories WHERE name = 'Партер' AND event_id = (SELECT id FROM events WHERE name = 'Джаз-вечер'))
),
(
    (SELECT id FROM users WHERE email = 'maria@mail.ru'),
    1500.00,
    (SELECT id FROM categories WHERE name = 'Стандарт' AND event_id = (SELECT id FROM events WHERE name = 'Большой стендап'))
),
(
    (SELECT id FROM users WHERE email = 'maria@mail.ru'),
    1000.00,
    (SELECT id FROM categories WHERE name = 'Балкон' AND event_id = (SELECT id FROM events WHERE name = 'Щелкунчик'))
),
(
    (SELECT id FROM users WHERE email = 'alex@mail.ru'),
    0.00,
    (SELECT id FROM categories WHERE name = 'Льготный' AND event_id = (SELECT id FROM events WHERE name = 'Щелкунчик'))
),
(
    (SELECT id FROM users WHERE email = 'alex@mail.ru'),
    0.00,
    (SELECT id FROM categories WHERE name = 'Льготный' AND event_id = (SELECT id FROM events WHERE name = 'Щелкунчик'))
);

COMMIT;
