-- The demo role may read technical files, but must never create, replace, or delete them.
-- RLS policies are additive in PostgreSQL; remove every pre-existing write policy
-- before recreating the intended staff-only access rules.
CREATE OR REPLACE FUNCTION public.is_staff()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid()
      AND role IN ('admin', 'technicien_biomedical', 'gestionnaire_stock', 'secretaire')
  )
$$;

ALTER TABLE public.asset_documents ENABLE ROW LEVEL SECURITY;

DO $$
DECLARE policy_name text;
BEGIN
  FOR policy_name IN
    SELECT policyname
    FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'asset_documents'
      AND cmd IN ('INSERT', 'UPDATE', 'DELETE', 'ALL')
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS %I ON public.asset_documents', policy_name);
  END LOOP;
END $$;

DROP POLICY IF EXISTS "documents staff write" ON public.asset_documents;
CREATE POLICY "documents staff write" ON public.asset_documents
FOR ALL TO authenticated
USING (public.is_staff())
WITH CHECK (public.is_staff());

-- Storage has its own RLS table. Remove only write rules for this bucket, keeping
-- any unrelated buckets untouched.
DO $$
DECLARE policy_name text;
BEGIN
  FOR policy_name IN
    SELECT policyname
    FROM pg_policies
    WHERE schemaname = 'storage'
      AND tablename = 'objects'
      AND cmd IN ('INSERT', 'UPDATE', 'DELETE', 'ALL')
      AND (qual LIKE '%asset-documents%' OR with_check LIKE '%asset-documents%')
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS %I ON storage.objects', policy_name);
  END LOOP;
END $$;

DROP POLICY IF EXISTS "asset documents staff upload" ON storage.objects;
DROP POLICY IF EXISTS "asset documents staff update" ON storage.objects;
DROP POLICY IF EXISTS "asset documents staff delete" ON storage.objects;
CREATE POLICY "asset documents staff upload" ON storage.objects
FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'asset-documents' AND public.is_staff());
CREATE POLICY "asset documents staff update" ON storage.objects
FOR UPDATE TO authenticated
USING (bucket_id = 'asset-documents' AND public.is_staff())
WITH CHECK (bucket_id = 'asset-documents' AND public.is_staff());
CREATE POLICY "asset documents staff delete" ON storage.objects
FOR DELETE TO authenticated
USING (bucket_id = 'asset-documents' AND public.is_staff());
