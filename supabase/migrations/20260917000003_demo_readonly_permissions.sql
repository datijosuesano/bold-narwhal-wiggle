-- Run after 20260917000002_add_demo_role.sql has completed successfully.
CREATE OR REPLACE FUNCTION public.is_staff()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$ SELECT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('admin','technicien_biomedical','gestionnaire_stock','secretaire','demo')) $$;

DROP POLICY IF EXISTS "demo assets view" ON public.assets;
DROP POLICY IF EXISTS "demo documents view" ON public.asset_documents;
CREATE POLICY "demo assets view" ON public.assets FOR SELECT TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'demo'));
CREATE POLICY "demo documents view" ON public.asset_documents FOR SELECT TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'demo'));
