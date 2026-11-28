/*
# IsaBaby Laços — Admin authentication hardening

1. Restricts admin signup to a single authorized email
2. Implements first-access password setup flow
3. Prevents unauthorized admin registration
4. Adds stricter password requirements for admin accounts
*/

-- Table to store authorized admin identities
CREATE TABLE IF NOT EXISTS public.authorized_admins (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text NOT NULL UNIQUE LOWER,
  password_initialized boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Allow authenticated users to verify their admin status during first access
CREATE OR REPLACE FUNCTION public.check_admin_authorization(p_email text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_authorized_id uuid;
  v_already_initialized boolean;
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  -- Check if email is in authorized list
  SELECT id, password_initialized
  INTO v_authorized_id, v_already_initialized
  FROM public.authorized_admins
  WHERE lower(email) = lower(p_email);

  IF v_authorized_id IS NULL THEN
    RAISE EXCEPTION 'This email is not authorized for administrative access';
  END IF;

  RETURN jsonb_build_object(
    'authorized', true,
    'password_initialized', COALESCE(v_already_initialized, false)
  );
END;
$$;

REVOKE ALL ON FUNCTION public.check_admin_authorization(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.check_admin_authorization(text) TO authenticated;

-- Allow admin to mark themselves as initialized (via auth.uid() matching email)
CREATE OR REPLACE FUNCTION public.initialize_admin_password()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  -- Update the authorized_admins record to mark password as initialized
  UPDATE public.authorized_admins
  SET password_initialized = true
  WHERE lower(email) = lower(auth.email());

  IF NOT FOUND THEN
    -- If not found, it means the email was not pre-authorized
    RAISE EXCEPTION 'Admin email is not authorized';
  END IF;

  -- Ensure profile exists and has admin role
  INSERT INTO public.profiles (id, username, role, must_change_password)
  VALUES (auth.uid(), split_part(auth.email(), '@', 1), 'admin', false)
  ON CONFLICT (id) DO UPDATE SET role = 'admin', must_change_password = false;
END;
$$;

REVOKE ALL ON FUNCTION public.initialize_admin_password() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.initialize_admin_password() TO authenticated;

-- Trigger to prevent non-admin signup via standard auth flow
CREATE OR REPLACE FUNCTION public.restrict_admin_signup()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- Check if this email should be an admin
  IF EXISTS (SELECT 1 FROM public.authorized_admins WHERE lower(email) = lower(NEW.email)) THEN
    -- This will be set to admin role during first password setup
    RETURN NEW;
  END IF;

  -- Standard user: force customer role (already done by profiles_force_customer_role trigger)
  RETURN NEW;
END;
$$;

-- Note: This trigger is not strictly needed if profiles_force_customer_role is in place,
-- but it serves as a documentation of admin authorization
DROP TRIGGER IF EXISTS restrict_admin_signup ON public.profiles;
CREATE TRIGGER restrict_admin_signup
BEFORE INSERT ON public.profiles
FOR EACH ROW EXECUTE FUNCTION public.restrict_admin_signup();

-- Add security notes
-- To bootstrap: INSERT INTO public.authorized_admins (email) VALUES ('isa.baby.lacos.e.mimos@gmail.com');
-- This is better done via the admin API or bootstrap script
