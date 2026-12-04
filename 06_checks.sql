BEGIN;
INSERT INTO public.books (title, isbn, price, stock, author_id, category_id)
VALUES ('Lab05 audit test', '9900000000001', 100, 2, 1, 1);
UPDATE public.lab05_catalog_edit SET price = 115, stock = 3
WHERE title = 'Lab05 audit test';
SELECT title, price, stock FROM public.books WHERE isbn = '9900000000001';
DELETE FROM public.books WHERE isbn = '9900000000001';

SELECT operation, table_name, changed_by,
       old_values->>'price' AS old_price, new_values->>'price' AS new_price
FROM public.audit_log
WHERE coalesce(new_values->>'isbn', old_values->>'isbn') = '9900000000001'
ORDER BY audit_id;

DO $$
BEGIN
    BEGIN
        INSERT INTO public.books (title, isbn, price, stock, author_id, category_id)
        VALUES ('Invalid test', 'invalid', 100, 2, 1, 1);
        RAISE EXCEPTION 'Validation did not reject the insert';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'Validation rejected invalid ISBN: %', SQLERRM;
    END;
END;
$$;
ROLLBACK;

SET ROLE lab05_catalog_reader;
SELECT current_user, count(*) FROM public.books;
SELECT has_table_privilege(current_user, 'public.books', 'UPDATE') AS can_update_books,
       has_table_privilege(current_user, 'public.customers', 'SELECT') AS can_read_customers,
       has_table_privilege(current_user, 'public.audit_log', 'SELECT') AS can_read_audit;
DO $$
BEGIN
    BEGIN
        UPDATE public.books SET stock = stock WHERE book_id = 1;
        RAISE EXCEPTION 'Unexpected permission to update books';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'UPDATE rejected: %', SQLERRM;
    END;
END;
$$;
RESET ROLE;
