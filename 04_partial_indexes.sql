CREATE INDEX IF NOT EXISTS idx_bench_completed_date
    ON lab05_bench.orders (order_date) INCLUDE (customer_id)
    WHERE status = 'completed';
CREATE INDEX IF NOT EXISTS idx_bench_cancelled_date
    ON lab05_bench.orders (order_date DESC) INCLUDE (order_id, customer_id)
    WHERE status = 'cancelled';
ANALYZE lab05_bench.orders;
