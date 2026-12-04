CREATE INDEX IF NOT EXISTS idx_bench_customer_date
    ON lab05_bench.orders (customer_id, order_date DESC);
CREATE INDEX IF NOT EXISTS idx_bench_date_status
    ON lab05_bench.orders (order_date, status);
CREATE INDEX IF NOT EXISTS idx_bench_status_date
    ON lab05_bench.orders (status, order_date DESC);
ANALYZE lab05_bench.orders;
