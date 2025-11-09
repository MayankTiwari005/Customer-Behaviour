select * from customer limit 30;

-- selecting gender based revenue (Helps in brand campaigns)

SELECT gender, SUM(purchase_amount) as revenue
FROM customer
GROUP BY gender;

-- customers used discount but still spent above average purchase amount

SELECT customer_id, purchase_amount
FROM customer
WHERE discount_applied='Yes' AND purchase_amount >=(SELECT AVG(purchase_amount) FROM customer);

-- top 5 products according with highest review rating

SELECT item_purchased, ROUND(AVG(review_rating::numeric),2) AS "AS PER AVERAGE REVIEW RATING"
FROM customer
GROUP BY item_purchased
ORDER BY AVG(review_rating) desc
LIMIT 5;

-- Compare the average purchase amount between standard and express shipping

SELECT shipping_type,
ROUND(AVG(purchase_amount),2)
FROM customer
WHERE shipping_type in ('Standard','Express')
GROUP BY shipping_type;

-- average spend and total revenue between subscribers and non subscribers

SELECT 
  subscription_status,
  COUNT(customer_id) AS total_customers,
  ROUND(AVG(purchase_amount), 2) AS avg_spend,
  ROUND(SUM(purchase_amount), 2) AS total_revenue
FROM customer
GROUP BY subscription_status
ORDER BY total_revenue, avg_spend DESC;

-- top 5 products having highest percentage of purchases with discounts applied
-- shows that what items sold when most when discount applied
-- func: sum of the cases when the case of discount is yes then counting the percentage


SELECT item_purchased,
ROUND(100 * SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END)/COUNT(*) , 2) AS discount_rate
FROM customer
GROUP BY item_purchased
ORDER BY discount_rate desc
LIMIT 5;


-- CUSTOMER SEGMENTATION
-- segmenting customers into New, Returning, and Loyal 
-- on the basis of previous purchase history and count of each segment

WITH customer_type AS(
	SELECT customer_id, previous_purchases,
		CASE 
			WHEN previous_purchases = 1 THEN 'New'
			WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
			ELSE 'Loyal'
		END AS customer_segment
	FROM customer
)
SELECT customer_segment, count(*) AS "Number of Customers"
FROM customer_type
GROUP BY customer_segment;

-- top 3 most purchased products within each category
-- 

WITH item_counts AS  (
	SELECT category,
	item_purchased,
	COUNT(customer_id) AS total_orders,
	ROW_NUMBER() OVER(PARTITION BY category ORDER BY COUNT(customer_id) DESC) AS item_rank
	FROM customer
	GROUP BY category, item_purchased
)
SELECT item_rank, category, item_purchased, total_orders
FROM item_counts
WHERE item_rank <=3;

-- Customers who are repeat buyers (5 in this case) also likely to subscribe

SELECT subscription_status,
COUNT(customer_id) AS repeat_buyers
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status;

-- revenue contribution of each age group

SELECT age_group, 
SUM(purchase_amount) AS total_revenue
FROM CUSTOMER
GROUP BY age_group
ORDER BY total_revenue DESC;
