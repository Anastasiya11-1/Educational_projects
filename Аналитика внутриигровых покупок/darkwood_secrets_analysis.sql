/* Проект «Секреты Тёмнолесья»
 * Цель проекта: изучить влияние характеристик игроков и их игровых персонажей
 * на покупку внутриигровой валюты «райские лепестки», а также оценить
 * активность игроков при совершении внутриигровых покупок
 *
 * Автор: Волкова Анастасия Викторовна
 * Дата: 25.11.2025
*/

-- Часть 1. Исследовательский анализ данных
-- Задача 1. Исследование доли платящих игроков

-- 1.1. Доля платящих пользователей по всем данным:
/* Запрос показывает, какую долю составляют игроки,
 * которые купили внутриигровую валюту «райские лепестки» за реальные деньги,
 * от общего количества зарегистрированных игроков.*/
SELECT
    COUNT(payer) AS count_users,
    SUM(payer) AS paying_users,
    ROUND(AVG(payer), 4) AS share_users
FROM fantasy.users;

-- 1.2. Доля платящих пользователей в разрезе расы персонажа:
-- Запрос показывает взаимосвязь доли платящих игроков от выбранной расы персонажа
SELECT
    race,
    SUM(payer) AS paying_users_race,
    COUNT(id) AS count_users_race,
    ROUND(AVG(u.payer), 4) AS share_users_race
FROM fantasy.race r
LEFT JOIN fantasy.users u ON u.race_id = r.race_id
GROUP BY race
ORDER BY share_users_race DESC;

-- Задача 2. Исследование внутриигровых покупок
-- 2.1. Статистические показатели по полю amount:
/* Запрос показывает внутриигровую активность игроков по покупке эпических предметов
 * за счёт игровой валюты, основываясь на статистических показателях.
 */
SELECT
    COUNT(amount) AS count,
    SUM(amount) AS sum,
    MIN(amount) AS min,
    MAX(amount) AS max,
    AVG(amount) AS avg,
    PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY amount) AS median,
    STDDEV(amount) AS standard_deviation
FROM fantasy.events
WHERE amount > 0;

-- 2.2. Аномальные нулевые покупки:
-- Запрос проверяет, встречаются ли покупки с нулевой стоимостью
SELECT
    SUM(
        CASE
            WHEN amount = 0 THEN 1
            ELSE 0
        END) AS zero_count,
    COUNT(amount) AS total,
    SUM(
        CASE
            WHEN amount = 0 THEN 1::DOUBLE PRECISION
            ELSE 0
        END) / COUNT(amount) AS share
FROM fantasy.events;

-- 2.3. Популярные эпические предметы:
-- Запрос показывает популярность предметов среди игроков
WITH sales_item_payer AS (
    SELECT
        item_code,
        COUNT(transaction_id) AS sales_item,
        COUNT(DISTINCT id) AS payer_item
    FROM fantasy.events
    WHERE amount > 0
    GROUP BY item_code),
total_payers AS (
    SELECT COUNT(DISTINCT id) AS total_payer
    FROM fantasy.events
    WHERE amount > 0)
SELECT
    i.game_items,
    sales_item_payer.item_code,
    sales_item,
    sales_item::float / SUM(sales_item) OVER () AS sales_share,
    payer_item::float / (SELECT total_payer FROM total_payers) AS payer_share
FROM sales_item_payer
JOIN fantasy.items AS i ON i.item_code = sales_item_payer.item_code
ORDER BY payer_share DESC;

-- Часть 2. Решение ad hoc-задачи
-- Задача: Зависимость активности игроков от расы персонажа:
/* Запрос анализирует данные об игроках и их покупках,
 * подсчитывая для каждой расы ключевые статистические показатели:
 * количество, долю и активность пользователей.
 */
WITH total_users_race AS (
    SELECT
        race_id,
        COUNT(id) AS total_users -- общее кол-во игроков для каждой расы
    FROM fantasy.users
    GROUP BY race_id),
in_game_payers_race AS (
    SELECT
        race_id,
        COUNT(DISTINCT CASE WHEN u.payer = 1 THEN u.id END) AS total_payers, -- кол-во платящих игроков
        COUNT(DISTINCT e.id) AS total_in_game_payers, -- количество внутриигровых покупателей
        COUNT(DISTINCT CASE WHEN u.payer = 1 THEN u.id END)::FLOAT / COUNT(DISTINCT e.id) AS payers_share -- доля платящих игроков от внутриигровых покупателей
    FROM fantasy.users AS u
    JOIN fantasy.events AS e ON u.id = e.id
    WHERE amount > 0
    GROUP BY race_id),
avg_count_purchase_race AS (
    SELECT
        race_id,
        AVG(count_purchase) AS avg_purchase -- среднее кол-во покупок на игрока по расе
    FROM (
        SELECT
            id,
            COUNT(transaction_id) AS count_purchase -- кол-во покупок на игрока
        FROM fantasy.events AS e
        WHERE amount > 0
        GROUP BY id) AS purchase_users
    JOIN fantasy.users AS u ON purchase_users.id = u.id
    GROUP BY race_id),
avg_amount_purchase_race AS (
    SELECT
        u.race_id,
        SUM(e.amount)::float / COUNT(transaction_id) AS avg_amount_purchase -- средняя стоимость одной покупки по расе
    FROM fantasy.events AS e
    JOIN fantasy.users AS u ON e.id = u.id
    WHERE amount > 0
    GROUP BY u.race_id),
avg_sum_purchase_race AS (
    SELECT
        race_id,
        AVG(sum_amount) AS avg_sum_purchase -- средняя суммарная стоимость покупок на игрока по расе
    FROM (
        SELECT
            id,
            SUM(amount) AS sum_amount -- суммарная стоимость покупок на игрока
        FROM fantasy.events
        WHERE amount > 0
        GROUP BY id) AS avg_amount_player
    JOIN fantasy.users AS u ON avg_amount_player.id = u.id
    GROUP BY race_id)
SELECT
    tur.race_id,
    race, -- название расы
    total_users, -- общее количество зарегистрированных игроков
    total_in_game_payers, -- количество игроков, которые совершают внутриигровые покупки
    ROUND((total_in_game_payers::float / total_users)::numeric, 3) AS in_game_payers_share, -- доля игроков, которые совершают внутриигровые покупки, от общего количества зарегистрированных игроков
    ROUND(payers_share::numeric, 3) AS payers_share, -- доля платящих игроков среди игроков, которые совершили внутриигровые покупки
    ROUND(avg_purchase::numeric) AS avg_purchase, -- среднее количество покупок на одного игрока, совершившего внутриигровые покупки
    ROUND(avg_amount_purchase::numeric, 1) AS avg_amount_purchase, -- средняя стоимость одной покупки на одного игрока, совершившего внутриигровые покупки
    ROUND(avg_sum_purchase::numeric, 1) AS avg_sum_purchase -- средняя суммарная стоимость всех покупок на одного игрока, совершившего внутриигровые покупки
FROM total_users_race AS tur
JOIN in_game_payers_race AS igpr ON igpr.race_id = tur.race_id
JOIN avg_count_purchase_race AS acpr ON acpr.race_id = tur.race_id
JOIN avg_amount_purchase_race AS aapr ON aapr.race_id = tur.race_id
JOIN avg_sum_purchase_race AS aspr ON aspr.race_id = tur.race_id
JOIN fantasy.race AS r ON r.race_id = tur.race_id
ORDER BY race;
