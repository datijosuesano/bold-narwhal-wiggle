-- The interventions screen is available to the whole staff team. Older
-- interventions can be assigned to a former technician or have no technician,
-- which made the edit form return zero rows under the former RLS rule.
-- Work-order routing remains administrator-only; this only covers intervention
-- reports that staff are already allowed to read.
DROP POLICY IF EXISTS "staff update interventions" ON public.interventions;

CREATE POLICY "staff update interventions" ON public.interventions
FOR UPDATE TO authenticated
USING (public.is_staff())
WITH CHECK (public.is_staff());
