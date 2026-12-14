-- Optional links and files used by the application workflow.
ALTER TABLE public.work_orders ADD COLUMN IF NOT EXISTS intervention_id UUID REFERENCES public.interventions(id) ON DELETE SET NULL;
ALTER TABLE public.messages ADD COLUMN IF NOT EXISTS attachment_url TEXT;
ALTER TABLE public.messages ADD COLUMN IF NOT EXISTS attachment_name TEXT;
ALTER TABLE public.contracts ADD COLUMN IF NOT EXISTS document_url TEXT;
ALTER TABLE public.contracts ADD COLUMN IF NOT EXISTS document_name TEXT;

INSERT INTO storage.buckets (id, name, public) VALUES ('message-attachments', 'message-attachments', true) ON CONFLICT (id) DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('contract-documents', 'contract-documents', true) ON CONFLICT (id) DO NOTHING;

CREATE POLICY "message attachment read" ON storage.objects FOR SELECT TO authenticated USING (bucket_id = 'message-attachments');
CREATE POLICY "message attachment upload" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = 'message-attachments');
CREATE POLICY "contract document read" ON storage.objects FOR SELECT TO authenticated USING (bucket_id = 'contract-documents');
CREATE POLICY "contract document upload" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = 'contract-documents');
