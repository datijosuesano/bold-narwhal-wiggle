CREATE TABLE IF NOT EXISTS public.notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  title text NOT NULL,
  message text NOT NULL,
  type text NOT NULL DEFAULT 'breakdown',
  is_read boolean NOT NULL DEFAULT false,
  link text,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "users read own notifications" ON public.notifications;
CREATE POLICY "users read own notifications" ON public.notifications
FOR SELECT TO authenticated
USING (user_id = auth.uid());

DROP POLICY IF EXISTS "users update own notifications" ON public.notifications;
CREATE POLICY "users update own notifications" ON public.notifications
FOR UPDATE TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

GRANT SELECT, UPDATE ON public.notifications TO authenticated;
REVOKE INSERT, DELETE ON public.notifications FROM anon, authenticated;

CREATE OR REPLACE FUNCTION public.create_portal_breakdown_notification()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  equipment_name text;
BEGIN
  IF NEW.title <> 'PANNE SIGNALÉE VIA PORTAIL' THEN
    RETURN NEW;
  END IF;

  SELECT name INTO equipment_name
  FROM public.assets
  WHERE id = NEW.asset_id;

  INSERT INTO public.notifications (user_id, title, message, type, link)
  SELECT
    p.id,
    'Nouvelle panne signalée',
    concat_ws(' - ', COALESCE(equipment_name, 'Équipement'), COALESCE(NEW.reporter_name, 'Client'), COALESCE(NEW.priority::text, '')),
    'breakdown',
    '/reported-breakdowns'
  FROM public.profiles p
  WHERE p.id = NEW.user_id
     OR p.role::text IN ('admin', 'technicien_biomedical', 'technicien biomedical');

  RETURN NEW;
END;
$$;

ALTER FUNCTION public.create_portal_breakdown_notification() OWNER TO postgres;

DROP TRIGGER IF EXISTS notify_portal_breakdown_insert ON public.work_orders;
CREATE TRIGGER notify_portal_breakdown_insert
AFTER INSERT ON public.work_orders
FOR EACH ROW
EXECUTE FUNCTION public.create_portal_breakdown_notification();

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime')
     AND NOT EXISTS (
       SELECT 1 FROM pg_publication_tables
       WHERE pubname = 'supabase_realtime'
         AND schemaname = 'public'
         AND tablename = 'notifications'
     ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.notifications;
  END IF;
END;
$$;
