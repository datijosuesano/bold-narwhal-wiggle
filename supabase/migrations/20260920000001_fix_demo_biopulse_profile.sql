-- Repair the account created before the role metadata was passed to the auth trigger.
-- This migration runs after 20260917000002_add_demo_role.sql.
-- The existing role-change trigger protects normal application writes. It is
-- disabled only for this exact, transactional data repair and re-enabled before
-- the transaction is committed.
BEGIN;

-- The deployed database uses a text role column protected by role_check. Add
-- the demo value while preserving every role used by older deployments.
ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS role_check;
ALTER TABLE public.profiles ADD CONSTRAINT role_check CHECK (role IN (
  'admin',
  'technicien_biomedical',
  'technicien biomedical',
  'gestionnaire_stock',
  'gestionnaire de stock',
  'secretaire',
  'secretary',
  'technician',
  'stock_manager',
  'user',
  'client',
  'demo'
));

ALTER TABLE public.profiles DISABLE TRIGGER USER;

UPDATE public.profiles
SET role = 'demo',
    specialite = 'VISITEUR'
WHERE lower(email) IN ('demobiopulse@gmail.com', 'demobiopulse@gmaill.com');

ALTER TABLE public.profiles ENABLE TRIGGER USER;

COMMIT;
