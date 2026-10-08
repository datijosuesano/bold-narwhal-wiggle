-- Some deployed projects created the interventions table before work_details
-- existed. The application keeps this field populated for compatibility.
ALTER TABLE public.interventions
ADD COLUMN IF NOT EXISTS work_details text;

UPDATE public.interventions
SET work_details = COALESCE(
  NULLIF(work_performed, ''),
  NULLIF(description, ''),
  NULLIF(title, ''),
  'Intervention enregistrée.'
)
WHERE work_details IS NULL;

NOTIFY pgrst, 'reload schema';
