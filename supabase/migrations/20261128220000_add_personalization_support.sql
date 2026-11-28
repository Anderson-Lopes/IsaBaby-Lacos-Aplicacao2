/*
# IsaBaby Laços — Personalization support

Adds personalization capability to products and order items.

1. Products can now have personalization enabled
2. Order items can store personalized data (name and finish)
3. Personalization is validated at insertion time
*/

-- Add personalization support to products table
ALTER TABLE public.products
  ADD COLUMN IF NOT EXISTS allow_personalization boolean NOT NULL DEFAULT false;

-- Add personalization fields to order_items
ALTER TABLE public.order_items
  ADD COLUMN IF NOT EXISTS personalized_name text,
  ADD COLUMN IF NOT EXISTS personalization_finish text
    CHECK (personalization_finish IS NULL OR personalization_finish IN ('Rosé', 'Dourado'));

-- Create index for personalization lookups
CREATE INDEX IF NOT EXISTS order_items_personalization_idx
  ON public.order_items (personalized_name, personalization_finish);

-- Validation function for personalization data
CREATE OR REPLACE FUNCTION public.validate_personalization()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public
AS $$
DECLARE
  product_allows_personalization boolean;
BEGIN
  -- If no personalization data, validation passes
  IF NEW.personalized_name IS NULL AND NEW.personalization_finish IS NULL THEN
    RETURN NEW;
  END IF;

  -- Both fields must be provided together if personalization is used
  IF (NEW.personalized_name IS NOT NULL) <> (NEW.personalization_finish IS NOT NULL) THEN
    RAISE EXCEPTION 'Personalization requires both name and finish';
  END IF;

  -- Check if product allows personalization
  SELECT allow_personalization INTO product_allows_personalization
  FROM public.products
  WHERE id = NEW.product_id;

  IF product_allows_personalization IS FALSE THEN
    RAISE EXCEPTION 'Product does not allow personalization';
  END IF;

  -- Name validation: max 30 chars, no empty/whitespace-only, no HTML
  IF NEW.personalized_name IS NOT NULL THEN
    NEW.personalized_name := trim(NEW.personalized_name);
    IF length(NEW.personalized_name) = 0 OR length(NEW.personalized_name) > 30 THEN
      RAISE EXCEPTION 'Personalization name must be between 1 and 30 characters';
    END IF;
    IF NEW.personalized_name ~ '<[^>]*>' THEN
      RAISE EXCEPTION 'Personalization name cannot contain HTML or scripts';
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS order_items_validate_personalization ON public.order_items;
CREATE TRIGGER order_items_validate_personalization
BEFORE INSERT OR UPDATE ON public.order_items
FOR EACH ROW EXECUTE FUNCTION public.validate_personalization();
