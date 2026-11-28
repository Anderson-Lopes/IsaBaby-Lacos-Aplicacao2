/*
# IsaBaby Laços — Authorized Admin Email Registration

This migration adds support for pre-authorized admin emails that can
only be used for administrative access.

Usage: Before deploying, run the bootstrap script to add the authorized admin email.
Bootstrap command: node scripts/bootstrap-admin.mjs
*/

-- Ensure authorized_admins table exists (may have been created in previous migration)
-- If it doesn't exist, create it. If it does, this is a no-op.
CREATE TABLE IF NOT EXISTS public.authorized_admins (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text NOT NULL UNIQUE LOWER,
  password_initialized boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS authorized_admins_email_lower_idx
  ON public.authorized_admins (lower(email));

-- Add helpful comments
COMMENT ON TABLE public.authorized_admins IS
  'Pre-authorized email addresses that are allowed to become administrators.
   The email must exist in auth.users before a profile with admin role can be created.';

COMMENT ON COLUMN public.authorized_admins.password_initialized IS
  'Tracks whether the admin has completed initial password setup.
   On first login, the admin must set up a password following security requirements.';

-- Function to get authorized admin status
CREATE OR REPLACE FUNCTION public.is_authorized_admin(p_email text)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.authorized_admins
    WHERE lower(email) = lower(p_email)
  );
$$;

REVOKE ALL ON FUNCTION public.is_authorized_admin(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_authorized_admin(text) TO anon, authenticated;

-- Enhance the handle_new_auth_user function to respect authorized_admins
CREATE OR REPLACE FUNCTION public.handle_new_auth_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  profile_username text;
  is_authorized_admin boolean;
  must_change_pwd boolean := false;
BEGIN
  profile_username := NULLIF(trim(NEW.raw_user_meta_data ->> 'username'), '');
  IF profile_username IS NULL THEN
    profile_username := split_part(NEW.email, '@', 1);
  END IF;

  -- Check if this email is a pre-authorized admin
  SELECT EXISTS (SELECT 1 FROM public.authorized_admins WHERE lower(email) = lower(NEW.email))
  INTO is_authorized_admin;

  -- If this is an authorized admin's first login, they must change their password
  IF is_authorized_admin THEN
    SELECT EXISTS (SELECT 1 FROM public.authorized_admins WHERE lower(email) = lower(NEW.email) AND NOT password_initialized)
    INTO must_change_pwd;
  END IF;

  INSERT INTO public.profiles (id, username, role, must_change_password)
  VALUES (
    NEW.id,
    profile_username,
    CASE WHEN is_authorized_admin THEN 'admin' ELSE 'customer' END,
    must_change_pwd
  )
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

-- Function to mark admin password as initialized after setup
CREATE OR REPLACE FUNCTION public.mark_admin_password_initialized()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF auth.uid() IS NULL OR auth.email() IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  -- Only update if this email is in authorized_admins
  UPDATE public.authorized_admins
  SET password_initialized = true
  WHERE lower(email) = lower(auth.email());

  IF NOT FOUND THEN
    -- Email is not in authorized_admins, so we cannot mark it as initialized
    -- This prevents unauthorized admins from claiming admin status
    RAISE EXCEPTION 'Email is not authorized for administrative access';
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.mark_admin_password_initialized() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.mark_admin_password_initialized() TO authenticated;

-- Function to verify admin setup on first access
CREATE OR REPLACE FUNCTION public.verify_admin_first_access()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_exists boolean;
  v_initialized boolean;
  v_profile_id uuid;
BEGIN
  IF auth.uid() IS NULL OR auth.email() IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  -- Check if email is authorized
  SELECT EXISTS (SELECT 1 FROM public.authorized_admins WHERE lower(email) = lower(auth.email()))
  INTO v_exists;

  IF NOT v_exists THEN
    RAISE EXCEPTION 'Email is not authorized for administrative access';
  END IF;

  -- Check if password has been initialized
  SELECT password_initialized INTO v_initialized
  FROM public.authorized_admins
  WHERE lower(email) = lower(auth.email());

  -- Ensure profile exists and has admin role
  SELECT id INTO v_profile_id
  FROM public.profiles
  WHERE id = auth.uid();

  IF v_profile_id IS NULL THEN
    INSERT INTO public.profiles (id, username, role, must_change_password)
    VALUES (auth.uid(), split_part(auth.email(), '@', 1), 'admin', NOT COALESCE(v_initialized, false))
    ON CONFLICT (id) DO UPDATE SET role = 'admin'
    WHERE profiles.id = auth.uid();
  END IF;

  RETURN jsonb_build_object(
    'authorized', true,
    'email', auth.email(),
    'password_initialized', COALESCE(v_initialized, false)
  );
END;
$$;

REVOKE ALL ON FUNCTION public.verify_admin_first_access() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.verify_admin_first_access() TO authenticated;
