-- Two read views and an editable catalog built from several tables.
CREATE OR REPLACE VIEW public.lab05_stock_by_category AS
SELECT c.category_id, c.name, count(b.book_id) AS titles,
       coalesce(sum(b.stock), 0) AS copies_in_stock
FROM public.categories AS c
LEFT JOIN public.books AS b USING (category_id)
GROUP BY c.category_id, c.name;

CREATE OR REPLACE VIEW public.lab05_customer_sales AS
SELECT c.customer_id, c.full_name, count(o.order_id) AS completed_orders,
       coalesce(sum(o.order_total), 0) AS total_spent
FROM public.customers AS c
LEFT JOIN public.orders AS source
    ON source.customer_id = c.customer_id AND source.status = 'completed'
LEFT JOIN public.order_summary AS o ON o.order_id = source.order_id
GROUP BY c.customer_id, c.full_name;

CREATE OR REPLACE VIEW public.lab05_catalog_edit AS
SELECT b.book_id, b.title, c.name AS category_name, b.price, b.stock
FROM public.books AS b
JOIN public.categories AS c USING (category_id);

CREATE OR REPLACE RULE lab05_catalog_update AS
ON UPDATE TO public.lab05_catalog_edit
DO INSTEAD
    UPDATE public.books SET price = NEW.price, stock = NEW.stock
    WHERE book_id = OLD.book_id;

CREATE TABLE IF NOT EXISTS public.audit_log (
    audit_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name text NOT NULL,
    operation text NOT NULL CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    changed_by name NOT NULL,
    old_values jsonb,
    new_values jsonb
);

CREATE OR REPLACE FUNCTION public.lab05_audit_book()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO public.audit_log
        (table_name, operation, changed_by, old_values, new_values)
    VALUES (
        TG_TABLE_NAME, TG_OP, current_user,
        CASE WHEN TG_OP <> 'INSERT' THEN to_jsonb(OLD) END,
        CASE WHEN TG_OP <> 'DELETE' THEN to_jsonb(NEW) END
    );
    RETURN NULL;
END;
$$;

CREATE OR REPLACE TRIGGER lab05_books_audit
AFTER INSERT OR UPDATE OR DELETE ON public.books
FOR EACH ROW EXECUTE FUNCTION public.lab05_audit_book();

CREATE OR REPLACE FUNCTION public.lab05_validate_book()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.title IS NULL OR btrim(NEW.title) = '' THEN
        RAISE EXCEPTION 'Title cannot be blank' USING ERRCODE = '23514';
    END IF;
    IF NEW.isbn IS NULL OR NEW.isbn !~ '^[0-9]{13}$' THEN
        RAISE EXCEPTION 'ISBN must contain 13 digits' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER lab05_books_validate
BEFORE INSERT ON public.books
FOR EACH ROW EXECUTE FUNCTION public.lab05_validate_book();

DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'lab05_catalog_reader') THEN
        CREATE ROLE lab05_catalog_reader LOGIN;
    END IF;
END;
$$;

GRANT CONNECT ON DATABASE bookstore_lab05 TO lab05_catalog_reader;
GRANT USAGE ON SCHEMA public TO lab05_catalog_reader;
GRANT SELECT ON public.books, public.categories, public.lab05_stock_by_category
TO lab05_catalog_reader;
