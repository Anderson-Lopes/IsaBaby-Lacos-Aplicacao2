DROP POLICY IF EXISTS "public_read_logos" ON storage.objects;
CREATE POLICY "public_read_logos" ON storage.objects FOR SELECT
  TO anon, authenticated
  USING (bucket_id = 'logos' AND name LIKE 'isababy-logo.%');
