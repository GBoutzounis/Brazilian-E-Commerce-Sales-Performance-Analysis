SELECT 
DATE_FORMAT(orders.order_purchase_timestamp, '%Y-%m') AS month,
ROUND(SUM(order_items.price),2) AS monthly_sales
FROM olist.orders JOIN olist.order_items
ON orders.order_id = order_items.order_id
WHERE orders.order_status = 'delivered'
GROUP BY month
ORDER BY month;






