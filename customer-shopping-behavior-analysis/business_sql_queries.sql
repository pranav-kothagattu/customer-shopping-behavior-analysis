
USE customer_behavior;

-- Q1. Which product categories contribute the most to the overall purchase value?
WITH category_performance AS (
    SELECT
        category,
        COUNT(*) AS total_customer_records,
        ROUND(SUM(purchase_amount), 2) AS total_purchase_value,
        ROUND(AVG(purchase_amount), 2) AS avg_purchase_amount
    FROM customer
    GROUP BY category
)
SELECT
    category,
    total_customer_records,
    total_purchase_value,
    avg_purchase_amount,
    ROUND(
        100.0 * total_purchase_value /
        SUM(total_purchase_value) OVER (), 2
    ) AS purchase_value_contribution_pct
FROM category_performance
ORDER BY total_purchase_value DESC;


-- Q2. Which products have unusually high customer dissatisfaction and should be prioritized for quality improvement?
SELECT
    category,
    item_purchased,
    COUNT(*) AS total_customer_records,
    ROUND(AVG(review_rating), 2) AS avg_review_rating,
    SUM(CASE WHEN review_rating <= 3 THEN 1 ELSE 0 END) AS low_rating_records,
    ROUND(
        100.0 * SUM(CASE WHEN review_rating <= 3 THEN 1 ELSE 0 END) / COUNT(*), 2
    ) AS dissatisfaction_percentage
FROM customer
GROUP BY category, item_purchased
HAVING COUNT(*) >= 20
ORDER BY dissatisfaction_percentage DESC, avg_review_rating ASC;


-- Q3. Which product categories perform best in each season in terms of purchase volume and purchase value?
WITH seasonal_performance AS (
    SELECT
        season,
        category,
        COUNT(*) AS total_customer_records,
        ROUND(SUM(purchase_amount), 2) AS total_purchase_value,
        ROUND(AVG(purchase_amount), 2) AS avg_purchase_amount,
        DENSE_RANK() OVER (
            PARTITION BY season
            ORDER BY SUM(purchase_amount) DESC
        ) AS category_rank
    FROM customer
    GROUP BY season, category
)
SELECT
    season,
    category,
    total_customer_records,
    total_purchase_value,
    avg_purchase_amount,
    category_rank
FROM seasonal_performance
ORDER BY season, category_rank;


-- Q4. How does discount usage relate to purchase amounts and customer satisfaction across product categories?
SELECT
    category,
    discount_applied,
    COUNT(*) AS total_customer_records,
    ROUND(AVG(purchase_amount), 2) AS avg_purchase_amount,
    ROUND(AVG(review_rating), 2) AS avg_review_rating,
    ROUND(
        100.0 * SUM(CASE WHEN review_rating >= 4 THEN 1 ELSE 0 END) / COUNT(review_rating), 2
    ) AS high_rating_percentage
FROM customer
GROUP BY category, discount_applied
ORDER BY category, discount_applied;


-- Q5. Which purchase-frequency groups demonstrate the strongest customer value and satisfaction?
SELECT
    frequency_of_purchases,
    COUNT(*) AS total_customer_records,
    ROUND(AVG(purchase_amount), 2) AS avg_purchase_amount,
    ROUND(AVG(review_rating), 2) AS avg_review_rating,
    ROUND(
        100.0 * SUM(CASE WHEN subscription_status = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2
    ) AS subscription_percentage
FROM customer
GROUP BY frequency_of_purchases
ORDER BY AVG(purchase_frequency_days) ASC;


-- Q6. Which shipping methods provide the best balance between customer satisfaction and purchase value?
SELECT
    shipping_type,
    COUNT(*) AS total_customer_records,
    ROUND(AVG(review_rating), 2) AS avg_review_rating,
    ROUND(
        100.0 * SUM(CASE WHEN review_rating >= 4 THEN 1 ELSE 0 END) / COUNT(review_rating), 2
    ) AS high_rating_percentage,
    ROUND(AVG(purchase_amount), 2) AS avg_purchase_amount
FROM customer
GROUP BY shipping_type
ORDER BY avg_review_rating DESC, high_rating_percentage DESC;


-- Q7. Which geographical markets represent the strongest opportunities for customer engagement and business expansion?
SELECT
    location,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(purchase_amount), 2) AS total_purchase_value,
    ROUND(AVG(purchase_amount), 2) AS avg_purchase_amount,
    ROUND(AVG(review_rating), 2) AS avg_review_rating,
    ROUND(
        100.0 * SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2
    ) AS discount_usage_percentage
FROM customer
GROUP BY location
HAVING COUNT(DISTINCT customer_id) >= 20
ORDER BY total_purchase_value DESC;


-- Q8. Which product sizes should receive greater inventory attention within each category?
WITH size_performance AS (
    SELECT
        category,
        size,
        COUNT(*) AS total_customer_records,
        ROUND(SUM(purchase_amount), 2) AS total_purchase_value,
        ROUND(
            100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY category), 2
        ) AS size_demand_percentage,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY COUNT(*) DESC
        ) AS size_rank
    FROM customer
    GROUP BY category, size
)
SELECT
    category,
    size,
    total_customer_records,
    total_purchase_value,
    size_demand_percentage,
    size_rank
FROM size_performance
ORDER BY category, size_rank;


-- Q9. Which product colors should be prioritized for different seasonal collections?
WITH color_performance AS (
    SELECT
        season,
        category,
        color,
        COUNT(*) AS total_customer_records,
        ROUND(SUM(purchase_amount), 2) AS total_purchase_value,
        DENSE_RANK() OVER (
            PARTITION BY season, category
            ORDER BY COUNT(*) DESC
        ) AS color_rank
    FROM customer
    GROUP BY season, category, color
)
SELECT
    season,
    category,
    color,
    total_customer_records,
    total_purchase_value,
    color_rank
FROM color_performance
WHERE color_rank <= 3
ORDER BY season, category, color_rank;


-- Q10. Which customer age groups and payment methods represent the strongest opportunities for improving the shopping experience?
SELECT
    age_group,
    payment_method,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(AVG(purchase_amount), 2) AS avg_purchase_amount,
    ROUND(AVG(review_rating), 2) AS avg_review_rating,
    ROUND(
        100.0 * COUNT(DISTINCT customer_id) /
        SUM(COUNT(DISTINCT customer_id)) OVER (PARTITION BY age_group), 2
    ) AS payment_method_share
FROM customer
GROUP BY age_group, payment_method
ORDER BY age_group, payment_method_share DESC;
