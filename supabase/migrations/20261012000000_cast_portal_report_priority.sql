CREATE OR REPLACE FUNCTION public.report_portal_breakdown(
  access_token text,
  reporter_name text,
  report_description text,
  report_priority text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  resolved_asset_id uuid;
  owner_id uuid;
  new_work_order_id uuid;
BEGIN
  IF char_length(trim(reporter_name)) = 0 OR char_length(trim(report_description)) = 0 THEN
    RAISE EXCEPTION 'Incomplete report';
  END IF;

  IF report_priority NOT IN ('Moyenne', 'Critique') THEN
    RAISE EXCEPTION 'Invalid report priority';
  END IF;

  SELECT t.asset_id, a.user_id INTO resolved_asset_id, owner_id
  FROM public.portal_access_tokens t
  JOIN public.assets a ON a.id = t.asset_id
  WHERE t.token::text = access_token AND t.active = true
  LIMIT 1;

  IF resolved_asset_id IS NULL THEN
    RAISE EXCEPTION 'Invalid portal token';
  END IF;

  INSERT INTO public.work_orders (
    user_id, asset_id, title, description, reporter_name,
    priority, status, maintenance_type, due_date
  ) VALUES (
    owner_id, resolved_asset_id, 'PANNE SIGNALÉE VIA PORTAIL', report_description,
    reporter_name, report_priority::public.priority_enum, 'Ouvert', 'Corrective', current_date
  ) RETURNING id INTO new_work_order_id;

  RETURN new_work_order_id;
END;
$$;

ALTER FUNCTION public.report_portal_breakdown(text, text, text, text)
OWNER TO postgres;

REVOKE ALL ON FUNCTION public.report_portal_breakdown(text, text, text, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.report_portal_breakdown(text, text, text, text) TO anon, authenticated;

NOTIFY pgrst, 'reload schema';
