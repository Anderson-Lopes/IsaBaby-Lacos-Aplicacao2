/*
  The administrative account is provisioned only by the service-role bootstrap.
  Public clients cannot read or modify the authorized email list.
*/
CREATE TABLE IF NOT EXISTS public.authorized_admins (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text NOT NULL UNIQUE,
  password_initialized boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT authorized_admin_email_only
    CHECK (lower(email) = 'isa.baby.lacos.e.mimos@gmail.com')
);

CREATE UNIQUE INDEX IF NOT EXISTS authorized_admins_email_lower_idx
  ON public.authorized_admins (lower(email));

ALTER TABLE public.authorized_admins ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.authorized_admins FROM PUBLIC, anon, authenticated;

-- A previous version installed a trigger that referenced an absent profiles.email.
DROP TRIGGER IF EXISTS restrict_admin_signup ON public.profiles;
