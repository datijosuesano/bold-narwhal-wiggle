-- Role based access: the administrator retains full access while staff receive
-- only the access needed for their work.
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$ SELECT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin') $$;

CREATE OR REPLACE FUNCTION public.is_staff()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$ SELECT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('admin','technicien_biomedical','gestionnaire_stock','secretaire')) $$;

ALTER TABLE public.work_orders ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "role work orders view" ON public.work_orders;
DROP POLICY IF EXISTS "role work orders create" ON public.work_orders;
DROP POLICY IF EXISTS "role work orders update" ON public.work_orders;
CREATE POLICY "role work orders view" ON public.work_orders FOR SELECT TO authenticated USING (public.is_staff());
CREATE POLICY "role work orders create" ON public.work_orders FOR INSERT TO authenticated WITH CHECK (public.is_admin() OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'secretaire'));
CREATE POLICY "role work orders update" ON public.work_orders FOR UPDATE TO authenticated USING (public.is_admin() OR assigned_to = auth.uid()) WITH CHECK (public.is_admin() OR assigned_to = auth.uid());

ALTER TABLE public.interventions ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "role interventions view" ON public.interventions;
DROP POLICY IF EXISTS "role interventions create" ON public.interventions;
DROP POLICY IF EXISTS "role interventions update" ON public.interventions;
CREATE POLICY "role interventions view" ON public.interventions FOR SELECT TO authenticated USING (public.is_staff());
CREATE POLICY "role interventions create" ON public.interventions FOR INSERT TO authenticated WITH CHECK (public.is_admin() OR (auth.uid() = technician_id AND EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'technicien_biomedical')));
CREATE POLICY "role interventions update" ON public.interventions FOR UPDATE TO authenticated USING (public.is_admin() OR technician_id = auth.uid()) WITH CHECK (public.is_admin() OR technician_id = auth.uid());

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "admin manages profiles" ON public.profiles;
CREATE POLICY "admin manages profiles" ON public.profiles FOR ALL TO authenticated USING (public.is_admin()) WITH CHECK (public.is_admin());

ALTER TABLE public.spare_parts ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "stock manager parts" ON public.spare_parts;
CREATE POLICY "stock manager parts" ON public.spare_parts FOR ALL TO authenticated USING (public.is_admin() OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'gestionnaire_stock')) WITH CHECK (public.is_admin() OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'gestionnaire_stock'));
