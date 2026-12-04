-- Run on bookstore_lab05. This data is only for performance tests.
DO $$
BEGIN
    IF current_database() <> 'bookstore_lab05' THEN
        RAISE EXCEPTION 'Use database bookstore_lab05';
    END IF;
END;
$$;

CREATE SCHEMA IF NOT EXISTS lab05_bench;

CREATE TABLE IF NOT EXISTS lab05_bench.orders (
    order_id integer PRIMARY KEY,
    customer_id integer NOT NULL,
    order_date timestamp NOT NULL,
    status varchar(20) NOT NULL
);

INSERT INTO lab05_bench.orders
SELECT
    n,
    1 + (n % 10),
    timestamp '2025-01-01' + n * interval '5 minutes',
    CASE
        WHEN n % 97 = 0 THEN 'cancelled'
        WHEN n % 119 = 0 THEN 'pending'
        ELSE 'completed'
    END
FROM generate_series(1, 120000) AS n
ON CONFLICT (order_id) DO NOTHING;

ANALYZE lab05_bench.orders;
