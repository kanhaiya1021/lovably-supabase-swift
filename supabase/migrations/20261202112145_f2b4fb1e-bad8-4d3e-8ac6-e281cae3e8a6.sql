DROP POLICY IF EXISTS product_images_public_read ON storage.objects;
CREATE POLICY product_images_admin_read
ON storage.objects
FOR SELECT
TO authenticated
USING (
  bucket_id = 'product-images'
  AND public.has_role((SELECT auth.uid()), 'admin'::public.app_role)
);