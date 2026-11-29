/*
  Support multiple authorized admin emails.
  
  This migration:
  1. Removes the email constraint that hardcoded a single admin email
  2. Updates the is_admin() function to work with multiple emails
  3. Allows both lopes12@gmail.com and isa.baby.lacos.e.mimos@gmail.com
*/

-- Drop the old constraint that limited to a single email
ALTER TABLE public.authorized_admins 
DROP CONSTRAINT IF EXISTS authorized_admin_email_only;

-- Update the is_admin() function to work with any authorized admin email
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
SET search_path = public, pg_temp
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles AS profile
    JOIN auth.users AS account ON account.id = profile.id
    WHERE profile.id = auth.uid()
      AND profile.role = 'admin'
      AND lower(account.email) IN (
        SELECT lower(email) FROM public.authorized_admins
      )
      AND account.email_confirmed_at IS NOT NULL
  );
$$;

-- Insert the second authorized admin email if not already present
INSERT INTO public.authorized_admins (email, password_initialized)
VALUES ('lopes12@gmail.com', false)
ON CONFLICT (email) DO NOTHING;

-- Ensure the first email is also in the table
INSERT INTO public.authorized_admins (email, password_initialized)
VALUES ('isa.baby.lacos.e.mimos@gmail.com', false)
ON CONFLICT (email) DO NOTHING;
