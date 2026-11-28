/*
# IsaBaby Laços — Update product functions to support personalization

Updates the save_product_with_options and save_product_with_gallery RPCs
to include allow_personalization parameter.
*/

CREATE OR REPLACE FUNCTION public.save_product_with_options(
  p_product_id uuid,
  p_name text,
  p_model text,
  p_description text,
  p_price numeric,
  p_quantity integer,
  p_status text,
  p_image_url text,
  p_category text,
  p_allow_personalization boolean,
  p_options jsonb
)
RETURNS public.products
LANGUAGE plpgsql
SET search_path = public
AS $$
DECLARE
  saved_product public.products;
BEGIN
  IF auth.uid() IS NULL OR NOT public.is_admin() THEN
    RAISE EXCEPTION 'Only administrators can manage products';
  END IF;
  IF p_options IS NULL OR jsonb_typeof(p_options) IS DISTINCT FROM 'array' THEN
    RAISE EXCEPTION 'Product options must be an array';
  END IF;
  IF EXISTS (
    SELECT 1
    FROM jsonb_array_elements(p_options) AS entry(value)
    WHERE NULLIF(trim(entry.value ->> 'name'), '') IS NULL
      OR jsonb_typeof(entry.value -> 'values') IS DISTINCT FROM 'array'
      OR CASE
        WHEN jsonb_typeof(entry.value -> 'values') = 'array'
          THEN jsonb_array_length(entry.value -> 'values') = 0
        ELSE true
      END
  ) THEN
    RAISE EXCEPTION 'Each product option needs a name and at least one value';
  END IF;

  IF p_product_id IS NULL THEN
    INSERT INTO public.products (
      name, model, description, price, quantity, status, image_url, category, allow_personalization
    )
    VALUES (
      trim(p_name), trim(p_model), trim(p_description), p_price, p_quantity, p_status,
      p_image_url, NULLIF(trim(p_category), ''), COALESCE(p_allow_personalization, false)
    )
    RETURNING * INTO saved_product;
  ELSE
    UPDATE public.products
    SET name = trim(p_name),
        model = trim(p_model),
        description = trim(p_description),
        price = p_price,
        quantity = p_quantity,
        status = p_status,
        image_url = p_image_url,
        category = NULLIF(trim(p_category), ''),
        allow_personalization = COALESCE(p_allow_personalization, false)
    WHERE id = p_product_id
    RETURNING * INTO saved_product;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'Product not found or access denied';
    END IF;
    DELETE FROM public.product_options WHERE product_id = saved_product.id;
  END IF;

  INSERT INTO public.product_options (product_id, option_name, option_values)
  SELECT saved_product.id, trim(entry.value ->> 'name'), entry.value -> 'values'
  FROM jsonb_array_elements(p_options) AS entry(value);

  RETURN saved_product;
END;
$$;

REVOKE ALL ON FUNCTION public.save_product_with_options(uuid, text, text, text, numeric, integer, text, text, text, boolean, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_product_with_options(uuid, text, text, text, numeric, integer, text, text, text, boolean, jsonb) TO authenticated;

CREATE OR REPLACE FUNCTION public.save_product_with_gallery(
  p_product_id uuid,
  p_name text,
  p_model text,
  p_description text,
  p_price numeric,
  p_quantity integer,
  p_status text,
  p_category text,
  p_allow_personalization boolean,
  p_options jsonb,
  p_image_urls text[]
)
RETURNS public.products
LANGUAGE plpgsql
SET search_path = public, pg_temp
AS $$
DECLARE
  saved public.products;
BEGIN
  IF p_image_urls IS NULL OR cardinality(p_image_urls) > 20 OR array_position(p_image_urls, NULL) IS NOT NULL THEN
    RAISE EXCEPTION 'Invalid product images';
  END IF;
  saved := public.save_product_with_options(
    p_product_id, p_name, p_model, p_description, p_price, p_quantity, p_status,
    p_image_urls[1], p_category, COALESCE(p_allow_personalization, false), p_options
  );
  UPDATE public.products SET image_urls = p_image_urls WHERE id = saved.id RETURNING * INTO saved;
  RETURN saved;
END;
$$;

REVOKE ALL ON FUNCTION public.save_product_with_gallery(uuid, text, text, text, numeric, integer, text, text, boolean, jsonb, text[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_product_with_gallery(uuid, text, text, text, numeric, integer, text, text, boolean, jsonb, text[]) TO authenticated;
