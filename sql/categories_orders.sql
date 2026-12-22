SELECT product_category_name_translation.english_name AS category,
COUNT(DISTINCT orders.order_id) AS total_orders
FROM olist.product_category_name_translation JOIN olist.products
ON product_category_name_translation.brazilian_name = products.product_category_name
JOIN olist.order_items ON products.product_id = order_items.product_id
JOIN olist.orders ON order_items.order_id = orders.order_id
WHERE orders.order_status = 'delivered'
GROUP BY category
ORDER BY total_orders DESC
LIMIT 10;

