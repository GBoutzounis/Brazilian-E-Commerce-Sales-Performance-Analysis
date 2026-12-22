SELECT MAX(order_purchase_timestamp) AS newest_order,
MIN(order_purchase_timestamp) AS oldest_order
FROM olist.orders
WHERE order_status = 'delivered';

SELECT DATE_FORMAT(orders.order_purchase_timestamp, '%Y-%m')
FROM olist.orders
WHERE order_status = 'delivered'
GROUP BY order_purchase_timestamp
ORDER BY order_purchase_timestamp ASC;

SELECT COUNT(*)
FROM olist.orders
WHERE order_status = 'delivered';

SELECT SUM(total_orders) AS total
FROM (
    SELECT customers.customer_state AS state,
           COUNT(DISTINCT orders.order_id) AS total_orders
    FROM olist.customers JOIN olist.orders
    ON customers.customer_id = orders.customer_id
    WHERE orders.order_status = 'delivered'
    GROUP BY state
) AS t;