-- Query 1: latest orders for a customer.
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, order_date, status
FROM lab05_bench.orders
WHERE customer_id = 3
ORDER BY order_date DESC
LIMIT 20;

-- Query 2: completed orders per customer for a narrow period.
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.full_name, count(*) AS completed_orders
FROM lab05_bench.orders AS o
JOIN public.customers AS c USING (customer_id)
WHERE o.status = 'completed'
  AND o.order_date >= timestamp '2025-06-01'
  AND o.order_date < timestamp '2025-06-02'
GROUP BY c.customer_id, c.full_name;

-- Query 3: the most recent cancelled orders.
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, customer_id, order_date
FROM lab05_bench.orders
WHERE status = 'cancelled'
ORDER BY order_date DESC
LIMIT 25;
