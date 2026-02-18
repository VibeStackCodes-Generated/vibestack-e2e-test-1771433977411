CREATE TYPE client_status AS ENUM ('prospect', 'active', 'paused', 'churned');

CREATE TYPE project_status AS ENUM ('briefing', 'production', 'review', 'delivered', 'invoiced');

CREATE TYPE deliverable_type AS ENUM ('logo', 'website', 'copy', 'video', 'photo', 'social', 'other');

CREATE TYPE deliverable_status AS ENUM ('brief', 'in-progress', 'internal-review', 'client-review', 'approved', 'delivered');

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE IF NOT EXISTS "clients" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "user_id" UUID NOT NULL,
  "company_name" TEXT NOT NULL,
  "contact_person" TEXT,
  "email" TEXT,
  "phone" TEXT,
  "country" TEXT,
  "contract_value" NUMERIC,
  "status" TEXT NOT NULL DEFAULT 'prospect',
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_clients_updated_at BEFORE UPDATE ON "clients" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "projects" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "user_id" UUID NOT NULL,
  "client_id" UUID NOT NULL,
  "name" TEXT NOT NULL,
  "project_manager_name" TEXT,
  "start_date" TIMESTAMPTZ,
  "deadline" TIMESTAMPTZ,
  "budget" NUMERIC,
  "status" TEXT NOT NULL DEFAULT 'briefing',
  "description" TEXT,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_projects_updated_at BEFORE UPDATE ON "projects" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "deliverables" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "user_id" UUID NOT NULL,
  "project_id" UUID NOT NULL,
  "title" TEXT NOT NULL,
  "type_val" TEXT NOT NULL DEFAULT 'other',
  "status" TEXT NOT NULL DEFAULT 'brief',
  "assignee_name" TEXT,
  "due_date" TIMESTAMPTZ,
  "revision_count" INTEGER NOT NULL DEFAULT 0,
  "notes" TEXT,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_deliverables_updated_at BEFORE UPDATE ON "deliverables" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "time_entries" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "user_id" UUID NOT NULL,
  "project_id" UUID NOT NULL,
  "deliverable_id" UUID,
  "person_name" TEXT NOT NULL,
  "hours" NUMERIC NOT NULL,
  "billable" BOOLEAN NOT NULL DEFAULT true,
  "date" TIMESTAMPTZ NOT NULL DEFAULT current_date,
  "description" TEXT,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_time_entries_updated_at BEFORE UPDATE ON "time_entries" FOR EACH ROW EXECUTE FUNCTION update_updated_at();



-- Stats function for deliverables

CREATE OR REPLACE FUNCTION get_deliverables_stats()
RETURNS TABLE(total_count bigint, avg_revision_count numeric, sum_revision_count numeric)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT
    count(*)::bigint,
    avg(revision_count)::numeric,
    sum(revision_count)::numeric
  FROM public.deliverables;
$$;