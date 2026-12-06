CREATE POLICY "Authenticated users upload product images"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'product-images');
CREATE POLICY "Authenticated users update products"
ON public.products
FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

GRANT UPDATE ON public.products TO authenticated;