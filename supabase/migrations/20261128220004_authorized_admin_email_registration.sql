/*
  Restrict administrative permissions to the confirmed, bootstrapped account.
  A matching email alone does not grant the admin role.
*/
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
      AND lower(account.email) = 'isa.baby.lacos.e.mimos@gmail.com'
      AND account.email_confirmed_at IS NOT NULL
  );
$$;

REVOKE ALL ON FUNCTION public.is_admin() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;

-- Remove functions from the earlier version that could grant admin privileges.
DROP TRIGGER IF EXISTS restrict_admin_signup ON public.profiles;
DROP FUNCTION IF EXISTS public.restrict_admin_signup();
DROP FUNCTION IF EXISTS public.initialize_admin_password();
DROP FUNCTION IF EXISTS public.verify_admin_first_access();
DROP FUNCTION IF EXISTS public.check_admin_authorization(text);
DROP FUNCTION IF EXISTS public.is_authorized_admin(text);
DROP FUNCTION IF EXISTS public.mark_admin_password_initialized();

CREATE OR REPLACE FUNCTION public.handle_new_auth_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  profile_username text;
BEGIN
  profile_username := NULLIF(trim(NEW.raw_user_meta_data ->> 'username'), '');
  IF profile_username IS NULL THEN
    profile_username := split_part(NEW.email, '@', 1);
  END IF;

  INSERT INTO public.profiles (id, username, role, must_change_password)
  VALUES (NEW.id, profile_username, 'customer', false)
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.complete_password_setup()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  UPDATE public.profiles
  SET must_change_password = false
  WHERE id = auth.uid();

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Profile not found for authenticated user';
  END IF;

  IF public.is_admin() THEN
    UPDATE public.authorized_admins
    SET password_initialized = true
    WHERE lower(email) = 'isa.baby.lacos.e.mimos@gmail.com';
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.complete_password_setup() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.complete_password_setup() TO authenticated;
