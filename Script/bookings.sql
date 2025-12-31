DROP TABLE IF EXISTS bookings;
-- ==================================================


-- table stracture for table 'bookings'

CREATE TABLE bookings(
    booking_id INT PRIMARY KEY,
    listing_name VARCHAR(255),
    host_id INT,
    host_name VARCHAR(50),
    neighbourhood_group VARCHAR(30),
    neighbourhood VARCHAR(50),
    latitude DECIMAL(11,8),
    longitude DECIMAL(11,8),
    room_type VARCHAR(50),
    price INT,
    minimum_nights INT,
    number_of_reviews INT,
    last_review DATE,
    reviews_per_month DECIMAL(4,2),
    calculated_host_listing_count INT,
    availability_365 INT
);
-- ==================================================

-- dumping data for table 'bookings'
COPY 
    bookings
FROM
    'F:\Git_project_2\Data_set\AB_NYC_2019.csv'
DELIMITER ',' CSV HEADER ENCODING 'UTF8';
--===================================================


-- Query OK, 48895 rows affected (1.23 sec)
SELECT
     * 
FROM
     bookings
 LIMIT 10;
-- ==================================================


-- Windows function with OVER() clause example

-- AVG price with over
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    price,
    AVG(price) OVER()
FROM
    bookings
LIMIT 10;
-- ==================================================

-- Average, minimum, and maximum price with OVER()
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    price,
    AVG(price) OVER(),
    MIN(price) OVER(),
    MAX(price) OVER()
FROM
    bookings
LIMIT 10;
-- ==================================================

-- Difference from average price with OVER()
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    price,
    ROUND(AVG(price) OVER(),2) AS avg_price,
    price - ROUND(AVG(price) OVER(),2) AS diff_from_avg
FROM
    bookings
LIMIT 10;
-- ==================================================
-- Percent of average prirce with OVER()
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    price,
    ROUND(AVG(price) OVER(),2) AS avg_price,
    ROUND(price / ROUND(AVG(price) OVER(),2) * 100,2) AS percent_of_price
FROM
    bookings 
LIMIT 10;

-- ==================================================

-- PARTITION BY clause example
--===================================================

-- PARTITION BY neighbourhood_group
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    neighbourhood,
    price,
   ROUND(AVG(price) OVER(PARTITION BY neighbourhood_group),2) AS avg_price_by_neigh_group
FROM
    bookings
LIMIT 10;

-- PARTITION BY nighbourhood_group and neighbourhood
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    neighbourhood,
    price,
    AVG(price) OVER(PARTITION BY neighbourhood_group)AS avg_price_by_neigh_group,
    AVG(price) OVER(PARTITION BY neighbourhood_group, neighbourhood) AS avg_price_by_both_groups
FROM
    bookings
LIMIT 10;

-- Neighbourhood group and neighbourhood group and neighbourhood delta

SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    neighbourhood,
    price,
    ROUND(AVG(price) OVER(PARTITION BY neighbourhood_group),2)AS avg_price_by_neigh_group,
    ROUND(AVG(price) OVER(PARTITION BY neighbourhood_group, neighbourhood),2)AS avg_price_by_neigh_and_group,
    ROUND(price - AVG(price) OVER(PARTITION BY neighbourhood_group, neighbourhood),2) AS delta_from_avg,
    ROUND(price - AVG(price) OVER(PARTITION BY neighbourhood_group, neighbourhood),2) AS delta_from_avg_group
FROM
    bookings;
-- =======================================================================================================================

--ROW_NUMBER() example
--========================================================================================================================
-- overall price ranking
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    neighbourhood,
    price,
    ROW_NUMBER() OVER(ORDER BY price DESC) AS overall_price_rank
FROM
    bookings;

-- neighbourhood price rank
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    neighbourhood,
    price,
    ROW_NUMBER() OVER(ORDER BY price DESC)AS overall_price_rank,
    ROW_NUMBER() OVER(PARTITION BY neighbourhood_group ORDER BY price DESC) AS neigh_group_price_rank
FROM
    bookings;

-- top 3 
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    neighbourhood,
    price,
    ROW_NUMBER() OVER(ORDER BY price)AS overall_price_rank,
    ROW_NUMBER() OVER(PARTITION BY neighbourhood_group ORDER BY price) AS neigh_group_price_rank,
    CASE
        WHEN ROW_NUMBER() OVER(PARTITION BY neighbourhood_group ORDER BY price) <=3 THEN 'yes'
        ELSE 'no'
    END AS top3_flag
FROM
    bookings;

-- RANK() example
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    neighbourhood,
    price,
    ROW_NUMBER() OVER(ORDER BY price DESC) AS overall_price_rank,
    RANK() OVER(ORDER BY price DESC) AS overall_price_rank_with_ties,
    ROW_NUMBER() OVER(PARTITION BY neighbourhood_group ORDER BY price DESC) AS neigh_group_price_rank,
    RANK() OVER(PARTITION BY neighbourhood_group ORDER BY price DESC) AS neigh_group_price_rank_with_ties 
FROM
    bookings;

-- DENSE_RANK() example
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    neighbourhood,
    price,
    ROW_NUMBER() OVER(ORDER BY price DESC) AS overall_price_rank,
    RANK() OVER(ORDER BY price DESC) AS overall_price_rank_with_ties,
    DENSE_RANK() OVER(ORDER BY price DESC) AS overall_price_dense_rank_with_ties
FROM
    bookings;

-- ===================================================================================================================

-- LAG() by 1 period
SELECT
    booking_id,
    listing_name,
    host_name,
    price,
    last_review,
    LAG(price) OVER(PARTITION BY host_name ORDER BY last_review) AS prev_price
FROM
    bookings;

-- LAG() by 2 periods
SELECT
    booking_id,
    listing_name,
    host_name,
    price,
    last_review,
    LAG(price,2) OVER(PARTITION BY host_name ORDER BY last_review) AS prev_price_2_periods
FROM
    bookings;

-- LEAD() by 1 period
SELECT
    booking_id,
    listing_name,
    host_name,
    price,
    last_review,
    LEAD(price) OVER(PARTITION BY host_name ORDER BY last_review) AS next_price
FROM
    bookings;

--==================================================================================================================
-- Top 3 with subquery to select only the "yes" values in the top3_flag column
SELECT
    *
FROM(
SELECT
    booking_id,
    listing_name,
    neighbourhood_group,
    neighbourhood,
    price,
    ROW_NUMBER() OVER(ORDER BY price DESC) AS overall_price_rank,
    ROW_NUMBER() OVER(PARTITION BY neighbourhood_group ORDER BY price DESC) AS neigh_group_price_rank,
    CASE
        WHEN ROW_NUMBER() OVER(PARTITION BY neighbourhood_group ORDER BY price DESC) <=3 THEN 'yes'
        ELSE 'no'
    END AS top3_flag
FROM
    bookings)AS a
WHERE
    top3_flag = 'yes';
--==================================================================================================================