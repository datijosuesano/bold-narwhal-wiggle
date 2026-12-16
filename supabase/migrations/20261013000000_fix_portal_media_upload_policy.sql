DROP POLICY IF EXISTS "portal media upload with active QR token" ON storage.objects;

CREATE POLICY "portal media upload with active QR token" ON storage.objects
FOR INSERT TO anon
WITH CHECK (
  bucket_id = 'asset-documents'
  AND (storage.foldername(name))[1] = 'portal-uploads'
  AND array_length(storage.foldername(name), 1) = 2
  AND public.is_active_portal_upload_token((storage.foldername(name))[2])
);
