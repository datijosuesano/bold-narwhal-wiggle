CREATE OR REPLACE FUNCTION public.is_active_portal_upload_token(token_value text)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.portal_access_tokens
    WHERE token::text = token_value
      AND active = true
  )
$$;

REVOKE ALL ON FUNCTION public.is_active_portal_upload_token(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_active_portal_upload_token(text) TO anon, authenticated;

DROP POLICY IF EXISTS "portal media upload with active QR token" ON storage.objects;
CREATE POLICY "portal media upload with active QR token" ON storage.objects
FOR INSERT TO anon
WITH CHECK (
  bucket_id = 'asset-documents'
  AND (storage.foldername(name))[1] = 'portal-uploads'
  AND (storage.foldername(name))[3] IS NOT NULL
  AND public.is_active_portal_upload_token((storage.foldername(name))[2])
);
