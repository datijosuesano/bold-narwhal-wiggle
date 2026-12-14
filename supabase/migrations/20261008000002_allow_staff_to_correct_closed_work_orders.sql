-- A closed work order can need an administrative correction (wording, date,
-- assignment or attached information).  The reporting/validation workflow is
-- still controlled separately; this only permits staff to save corrections to
-- an order that was already closed.
DROP POLICY IF EXISTS "staff correct closed work orders" ON public.work_orders;

CREATE POLICY "staff correct closed work orders" ON public.work_orders
FOR UPDATE TO authenticated
USING (public.is_staff() AND status = 'Terminé')
WITH CHECK (public.is_staff());
