SELECT customers.customer_state AS state,
COUNT(DISTINCT orders.order_id) AS total_orders
FROM olist.customers JOIN olist.orders
ON customers.customer_id = orders.customer_id
WHERE orders.order_status = 'delivered'
GROUP BY state
ORDER BY total_orders DESC;

