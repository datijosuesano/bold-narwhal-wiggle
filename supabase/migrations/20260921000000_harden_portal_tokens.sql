-- Portal tokens are bearer credentials. They must never be enumerable or
-- mutable by anonymous users, or by arbitrary authenticated users.
-- Keep this migration self-contained for existing projects that predate the
-- role-permissions migration.
CREATE OR REPLACE FUNCTION public.is_staff()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles
    WHERE id = auth.uid()
      AND role IN ('admin', 'technicien_biomedical', 'gestionnaire_stock', 'secretaire')
  )
$$;

ALTER TABLE public.portal_access_tokens ENABLE ROW LEVEL SECURITY;

DO $$
DECLARE policy_name text;
BEGIN
  FOR policy_name IN
    SELECT policyname FROM pg_policies
    WHERE schemaname = 'public' AND tablename = 'portal_access_tokens'
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS %I ON public.portal_access_tokens', policy_name);
  END LOOP;
END $$;

REVOKE ALL ON TABLE public.portal_access_tokens FROM anon;
-- Tokens are bearer secrets: they are never readable through the REST API.
-- Staff actions that require one are mediated by the narrowly scoped function
-- below, which prevents table-wide enumeration from a browser session.
GRANT INSERT, UPDATE, DELETE ON TABLE public.portal_access_tokens TO authenticated;

CREATE POLICY "staff manage portal tokens" ON public.portal_access_tokens
FOR ALL TO authenticated
USING (public.is_staff())
WITH CHECK (public.is_staff());

CREATE OR REPLACE FUNCTION public.get_portal_token_for_asset(requested_asset_id uuid)
RETURNS TABLE(token text)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_staff() THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  RETURN QUERY
  SELECT t.token::text
  FROM public.portal_access_tokens t
  WHERE t.asset_id = requested_asset_id AND t.active = true
  ORDER BY t.created_at DESC
  LIMIT 1;
END;
$$;

REVOKE ALL ON FUNCTION public.get_portal_token_for_asset(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_portal_token_for_asset(uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.get_or_create_portal_token(requested_asset_id uuid)
RETURNS TABLE(token text, active boolean)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_staff() THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  RETURN QUERY
  SELECT t.token::text, t.active
  FROM public.portal_access_tokens t
  WHERE t.asset_id = requested_asset_id
  ORDER BY t.created_at DESC
  LIMIT 1;

  IF NOT FOUND THEN
    RETURN QUERY
    INSERT INTO public.portal_access_tokens (asset_id, token, active)
    VALUES (requested_asset_id, gen_random_uuid()::text, true)
    RETURNING portal_access_tokens.token::text, portal_access_tokens.active;
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.set_portal_token_active(requested_asset_id uuid, requested_active boolean)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_staff() THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  UPDATE public.portal_access_tokens
  SET active = requested_active
  WHERE asset_id = requested_asset_id;
END;
$$;

REVOKE ALL ON FUNCTION public.get_or_create_portal_token(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.set_portal_token_active(uuid, boolean) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_or_create_portal_token(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.set_portal_token_active(uuid, boolean) TO authenticated;

-- The public portal can validate only the token it presents. It receives only
-- the associated asset id, not the token collection or other token metadata.
CREATE OR REPLACE FUNCTION public.resolve_portal_token(access_token text)
RETURNS TABLE(asset_id uuid)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  UPDATE public.portal_access_tokens
  SET last_accessed_at = now()
  WHERE token::text = access_token AND active = true;

  RETURN QUERY
  SELECT t.asset_id
  FROM public.portal_access_tokens t
  WHERE t.token::text = access_token AND t.active = true;
END;
$$;

REVOKE ALL ON FUNCTION public.resolve_portal_token(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.resolve_portal_token(text) TO anon, authenticated;
