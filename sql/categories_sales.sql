SELECT product_category_name_translation.english_name AS category,
ROUND(SUM(order_items.price),2) AS total_sales
FROM olist.product_category_name_translation JOIN olist.products
ON product_category_name_translation.brazilian_name = products.product_category_name
JOIN olist.order_items ON products.product_id = order_items.product_id
JOIN olist.orders ON order_items.order_id = orders.order_id
WHERE orders.order_status = 'delivered'
GROUP BY category
ORDER BY total_sales DESC
LIMIT 10;