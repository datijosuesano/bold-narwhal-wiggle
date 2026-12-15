-- The public report RPC must bypass work_orders RLS only after validating
-- the active QR token. Keep the table policies restricted to staff.
ALTER FUNCTION public.report_portal_breakdown(text, text, text, text)
OWNER TO postgres;

NOTIFY pgrst, 'reload schema';
