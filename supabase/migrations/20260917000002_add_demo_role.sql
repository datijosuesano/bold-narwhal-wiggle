-- Must run on its own: PostgreSQL commits a new enum value before it can be used.
ALTER TYPE public.role_enum ADD VALUE IF NOT EXISTS 'demo';
