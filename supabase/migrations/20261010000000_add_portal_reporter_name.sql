ALTER TABLE public.work_orders
ADD COLUMN IF NOT EXISTS reporter_name text;

NOTIFY pgrst, 'reload schema';
