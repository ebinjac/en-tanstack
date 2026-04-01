CREATE SCHEMA "ensemble";
--> statement-breakpoint
CREATE TYPE "ensemble"."link_visibility" AS ENUM('private', 'public');--> statement-breakpoint
CREATE TYPE "ensemble"."application_status" AS ENUM('active', 'inactive', 'deprecated', 'archived');--> statement-breakpoint
CREATE TYPE "ensemble"."approval_status" AS ENUM('pending', 'approved', 'rejected', 'processed');--> statement-breakpoint
CREATE TYPE "ensemble"."sync_status" AS ENUM('pending', 'syncing', 'success', 'failed');--> statement-breakpoint
CREATE TYPE "ensemble"."turnover_section" AS ENUM('RFC', 'INC', 'ALERTS', 'MIM', 'COMMS', 'FYI');--> statement-breakpoint
CREATE TYPE "ensemble"."turnover_status" AS ENUM('OPEN', 'RESOLVED');--> statement-breakpoint
CREATE TYPE "ensemble"."import_mode" AS ENUM('AUTO', 'REVIEW');--> statement-breakpoint
CREATE TYPE "ensemble"."itsm_record_status" AS ENUM('PENDING', 'IMPORTED', 'REJECTED');--> statement-breakpoint
CREATE TYPE "ensemble"."itsm_record_type" AS ENUM('RFC', 'INC');--> statement-breakpoint
CREATE TABLE "ensemble"."application_group_memberships" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"group_id" uuid NOT NULL,
	"application_id" uuid NOT NULL,
	"display_order" integer DEFAULT 0 NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "ensemble"."application_groups" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"team_id" uuid NOT NULL,
	"name" varchar(100) NOT NULL,
	"description" text,
	"color" varchar(20) DEFAULT '#6366f1',
	"display_order" integer DEFAULT 0 NOT NULL,
	"is_enabled" boolean DEFAULT true NOT NULL,
	"created_by" varchar(255) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_by" varchar(255),
	"updated_at" timestamp with time zone
);
--> statement-breakpoint
CREATE TABLE "ensemble"."link_categories" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"team_id" uuid NOT NULL,
	"name" varchar(100) NOT NULL,
	"description" text,
	"created_by" varchar(255) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "ensemble"."links" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"team_id" uuid NOT NULL,
	"application_id" uuid,
	"category_id" uuid,
	"title" varchar(255) NOT NULL,
	"url" text NOT NULL,
	"description" text,
	"visibility" "ensemble"."link_visibility" DEFAULT 'private' NOT NULL,
	"tags" text[],
	"usage_count" integer DEFAULT 0 NOT NULL,
	"created_by" varchar(255) NOT NULL,
	"user_email" varchar(255) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_by" varchar(255),
	"updated_at" timestamp with time zone,
	CONSTRAINT "links_url_check" CHECK ("ensemble"."links"."url" ~* '^https?://.+')
);
--> statement-breakpoint
CREATE TABLE "ensemble"."scorecard_availability" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"scorecard_entry_id" uuid NOT NULL,
	"year" integer NOT NULL,
	"month" integer NOT NULL,
	"availability" numeric(5, 2) NOT NULL,
	"reason" text,
	"created_by" varchar(255) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_by" varchar(255),
	"updated_at" timestamp with time zone
);
--> statement-breakpoint
CREATE TABLE "ensemble"."scorecard_entries" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"application_id" uuid NOT NULL,
	"scorecard_identifier" varchar(100) NOT NULL,
	"name" varchar(255) NOT NULL,
	"availability_threshold" numeric(5, 2) DEFAULT '98.00' NOT NULL,
	"volume_change_threshold" numeric(5, 2) DEFAULT '20.00' NOT NULL,
	"created_by" varchar(255) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_by" varchar(255),
	"updated_at" timestamp with time zone,
	CONSTRAINT "scorecard_entries_scorecard_identifier_unique" UNIQUE("scorecard_identifier")
);
--> statement-breakpoint
CREATE TABLE "ensemble"."scorecard_publish_status" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"team_id" uuid NOT NULL,
	"year" integer NOT NULL,
	"month" integer NOT NULL,
	"is_published" boolean DEFAULT false NOT NULL,
	"published_by" varchar(255),
	"published_at" timestamp with time zone,
	"unpublished_by" varchar(255),
	"unpublished_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone
);
--> statement-breakpoint
CREATE TABLE "ensemble"."scorecard_volume" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"scorecard_entry_id" uuid NOT NULL,
	"year" integer NOT NULL,
	"month" integer NOT NULL,
	"volume" bigint NOT NULL,
	"reason" text,
	"created_by" varchar(255) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_by" varchar(255),
	"updated_at" timestamp with time zone
);
--> statement-breakpoint
CREATE TABLE "ensemble"."applications" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"team_id" uuid NOT NULL,
	"asset_id" integer NOT NULL,
	"application_name" varchar(255) NOT NULL,
	"tla" varchar(12) NOT NULL,
	"life_cycle_status" varchar(50),
	"tier" varchar(50),
	"vp_name" varchar(100),
	"vp_email" varchar(255),
	"director_name" varchar(100),
	"director_email" varchar(255),
	"escalation_email" varchar(255),
	"contact_email" varchar(255),
	"team_email" varchar(255),
	"application_owner_name" varchar(100),
	"application_owner_email" varchar(255),
	"application_owner_band" varchar(10),
	"application_manager_name" varchar(100),
	"application_manager_email" varchar(255),
	"application_manager_band" varchar(10),
	"application_owner_leader1_name" varchar(100),
	"application_owner_leader1_email" varchar(255),
	"application_owner_leader1_band" varchar(10),
	"application_owner_leader2_name" varchar(100),
	"application_owner_leader2_email" varchar(255),
	"application_owner_leader2_band" varchar(10),
	"owner_svp_name" varchar(100),
	"owner_svp_email" varchar(255),
	"owner_svp_band" varchar(10),
	"business_owner_name" varchar(100),
	"business_owner_email" varchar(255),
	"business_owner_band" varchar(10),
	"business_owner_leader1_name" varchar(100),
	"business_owner_leader1_email" varchar(255),
	"business_owner_leader1_band" varchar(10),
	"production_support_owner_name" varchar(100),
	"production_support_owner_email" varchar(255),
	"production_support_owner_band" varchar(10),
	"production_support_owner_leader1_name" varchar(100),
	"production_support_owner_leader1_email" varchar(255),
	"production_support_owner_leader1_band" varchar(10),
	"pmo_name" varchar(100),
	"pmo_email" varchar(255),
	"pmo_band" varchar(10),
	"unit_cio_name" varchar(100),
	"unit_cio_email" varchar(255),
	"unit_cio_band" varchar(10),
	"snow_group" varchar(255),
	"slack_channel" varchar(100),
	"description" text,
	"status" "ensemble"."application_status" DEFAULT 'active' NOT NULL,
	"last_central_api_sync" timestamp with time zone,
	"central_api_sync_status" "ensemble"."sync_status" DEFAULT 'pending',
	"sync_error_message" text,
	"created_by" varchar(255) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_by" varchar(255) NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "applications_slack_check" CHECK ("ensemble"."applications"."slack_channel" IS NULL OR "ensemble"."applications"."slack_channel" LIKE '#%'),
	CONSTRAINT "applications_email_checks" CHECK (
    ("ensemble"."applications"."vp_email" IS NULL OR "ensemble"."applications"."vp_email" ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+.[A-Za-z]{2,}$') AND
    ("ensemble"."applications"."director_email" IS NULL OR "ensemble"."applications"."director_email" ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+.[A-Za-z]{2,}$') AND
    ("ensemble"."applications"."escalation_email" IS NULL OR "ensemble"."applications"."escalation_email" ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+.[A-Za-z]{2,}$') AND
    ("ensemble"."applications"."contact_email" IS NULL OR "ensemble"."applications"."contact_email" ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+.[A-Za-z]{2,}$') AND
    ("ensemble"."applications"."team_email" IS NULL OR "ensemble"."applications"."team_email" ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+.[A-Za-z]{2,}$') AND
    ("ensemble"."applications"."application_owner_email" IS NULL OR "ensemble"."applications"."application_owner_email" ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+.[A-Za-z]{2,}$') AND
    ("ensemble"."applications"."application_manager_email" IS NULL OR "ensemble"."applications"."application_manager_email" ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+.[A-Za-z]{2,}$') AND
    ("ensemble"."applications"."business_owner_email" IS NULL OR "ensemble"."applications"."business_owner_email" ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+.[A-Za-z]{2,}$') AND
    ("ensemble"."applications"."production_support_owner_email" IS NULL OR "ensemble"."applications"."production_support_owner_email" ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+.[A-Za-z]{2,}$')
  )
);
--> statement-breakpoint
CREATE TABLE "ensemble"."team_registration_requests" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"team_name" varchar(100) NOT NULL,
	"user_group" varchar(100) NOT NULL,
	"admin_group" varchar(100) NOT NULL,
	"contact_name" varchar(100) NOT NULL,
	"contact_email" varchar(255) NOT NULL,
	"status" "ensemble"."approval_status" DEFAULT 'pending' NOT NULL,
	"requested_by" varchar(255) NOT NULL,
	"requested_at" timestamp with time zone DEFAULT now() NOT NULL,
	"reviewed_by" varchar(255),
	"reviewed_at" timestamp with time zone,
	"comments" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone,
	CONSTRAINT "team_reg_email_check" CHECK ("ensemble"."team_registration_requests"."contact_email" ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+.[A-Za-z]{2,}$')
);
--> statement-breakpoint
CREATE TABLE "ensemble"."teams" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"team_name" varchar(100) NOT NULL,
	"user_group" varchar(100) NOT NULL,
	"admin_group" varchar(100) NOT NULL,
	"contact_name" varchar(100) NOT NULL,
	"contact_email" varchar(255) NOT NULL,
	"is_active" boolean DEFAULT true NOT NULL,
	"turnover_grouping_enabled" boolean DEFAULT false NOT NULL,
	"created_by" varchar(255) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_by" varchar(255),
	"updated_at" timestamp with time zone,
	CONSTRAINT "teams_team_name_unique" UNIQUE("team_name"),
	CONSTRAINT "teams_email_check" CHECK ("ensemble"."teams"."contact_email" ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+.[A-Za-z]{2,}$')
);
--> statement-breakpoint
CREATE TABLE "ensemble"."finalized_turnovers" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"team_id" uuid NOT NULL,
	"snapshot_data" json NOT NULL,
	"total_applications" varchar(10) NOT NULL,
	"total_entries" varchar(10) NOT NULL,
	"important_count" varchar(10) NOT NULL,
	"notes" text,
	"finalized_by" varchar(255) NOT NULL,
	"finalized_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "ensemble"."turnover_comms_details" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"entry_id" uuid NOT NULL,
	"email_subject" varchar(255),
	"slack_link" text,
	CONSTRAINT "turnover_comms_details_entry_id_unique" UNIQUE("entry_id")
);
--> statement-breakpoint
CREATE TABLE "ensemble"."turnover_entries" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"team_id" uuid NOT NULL,
	"application_id" uuid NOT NULL,
	"section" "ensemble"."turnover_section" NOT NULL,
	"title" varchar(255) NOT NULL,
	"description" text,
	"comments" text,
	"status" "ensemble"."turnover_status" DEFAULT 'OPEN' NOT NULL,
	"is_important" boolean DEFAULT false NOT NULL,
	"created_by" varchar(255) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_by" varchar(255),
	"updated_at" timestamp with time zone,
	"resolved_by" varchar(255),
	"resolved_at" timestamp with time zone
);
--> statement-breakpoint
CREATE TABLE "ensemble"."turnover_inc_details" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"entry_id" uuid NOT NULL,
	"incident_number" varchar(50) NOT NULL,
	CONSTRAINT "turnover_inc_details_entry_id_unique" UNIQUE("entry_id")
);
--> statement-breakpoint
CREATE TABLE "ensemble"."turnover_mim_details" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"entry_id" uuid NOT NULL,
	"mim_link" text NOT NULL,
	"mim_slack_link" text,
	CONSTRAINT "turnover_mim_details_entry_id_unique" UNIQUE("entry_id")
);
--> statement-breakpoint
CREATE TABLE "ensemble"."turnover_rfc_details" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"entry_id" uuid NOT NULL,
	"rfc_number" varchar(50) NOT NULL,
	"rfc_status" varchar(50) NOT NULL,
	"cmdb_ci" varchar(255),
	"validated_by" varchar(255) NOT NULL,
	CONSTRAINT "turnover_rfc_details_entry_id_unique" UNIQUE("entry_id")
);
--> statement-breakpoint
CREATE TABLE "ensemble"."turnover_app_assignment_groups" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"application_id" uuid NOT NULL,
	"type" "ensemble"."itsm_record_type" NOT NULL,
	"group_name" varchar(255) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "ensemble"."turnover_app_cmdb_cis" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"application_id" uuid NOT NULL,
	"cmdb_ci_name" varchar(255) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "ensemble"."turnover_itsm_records" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"team_id" uuid NOT NULL,
	"application_id" uuid,
	"external_id" varchar(50) NOT NULL,
	"type" "ensemble"."itsm_record_type" NOT NULL,
	"status" "ensemble"."itsm_record_status" DEFAULT 'PENDING' NOT NULL,
	"raw_data" jsonb NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone
);
--> statement-breakpoint
CREATE TABLE "ensemble"."turnover_settings" (
	"team_id" uuid PRIMARY KEY NOT NULL,
	"max_search_days" integer DEFAULT 30 NOT NULL,
	"rfc_import_mode" "ensemble"."import_mode" DEFAULT 'REVIEW' NOT NULL,
	"inc_import_mode" "ensemble"."import_mode" DEFAULT 'REVIEW' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone
);
--> statement-breakpoint
ALTER TABLE "ensemble"."application_group_memberships" ADD CONSTRAINT "application_group_memberships_group_id_application_groups_id_fk" FOREIGN KEY ("group_id") REFERENCES "ensemble"."application_groups"("id") ON DELETE cascade ON UPDATE cascade;--> statement-breakpoint
ALTER TABLE "ensemble"."application_group_memberships" ADD CONSTRAINT "application_group_memberships_application_id_applications_id_fk" FOREIGN KEY ("application_id") REFERENCES "ensemble"."applications"("id") ON DELETE cascade ON UPDATE cascade;--> statement-breakpoint
ALTER TABLE "ensemble"."application_groups" ADD CONSTRAINT "application_groups_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "ensemble"."teams"("id") ON DELETE cascade ON UPDATE cascade;--> statement-breakpoint
ALTER TABLE "ensemble"."link_categories" ADD CONSTRAINT "link_categories_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "ensemble"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."links" ADD CONSTRAINT "links_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "ensemble"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."links" ADD CONSTRAINT "links_application_id_applications_id_fk" FOREIGN KEY ("application_id") REFERENCES "ensemble"."applications"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."links" ADD CONSTRAINT "links_category_id_link_categories_id_fk" FOREIGN KEY ("category_id") REFERENCES "ensemble"."link_categories"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."scorecard_availability" ADD CONSTRAINT "scorecard_availability_scorecard_entry_id_scorecard_entries_id_fk" FOREIGN KEY ("scorecard_entry_id") REFERENCES "ensemble"."scorecard_entries"("id") ON DELETE cascade ON UPDATE cascade;--> statement-breakpoint
ALTER TABLE "ensemble"."scorecard_entries" ADD CONSTRAINT "scorecard_entries_application_id_applications_id_fk" FOREIGN KEY ("application_id") REFERENCES "ensemble"."applications"("id") ON DELETE cascade ON UPDATE cascade;--> statement-breakpoint
ALTER TABLE "ensemble"."scorecard_publish_status" ADD CONSTRAINT "scorecard_publish_status_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "ensemble"."teams"("id") ON DELETE cascade ON UPDATE cascade;--> statement-breakpoint
ALTER TABLE "ensemble"."scorecard_volume" ADD CONSTRAINT "scorecard_volume_scorecard_entry_id_scorecard_entries_id_fk" FOREIGN KEY ("scorecard_entry_id") REFERENCES "ensemble"."scorecard_entries"("id") ON DELETE cascade ON UPDATE cascade;--> statement-breakpoint
ALTER TABLE "ensemble"."applications" ADD CONSTRAINT "applications_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "ensemble"."teams"("id") ON DELETE restrict ON UPDATE cascade;--> statement-breakpoint
ALTER TABLE "ensemble"."finalized_turnovers" ADD CONSTRAINT "finalized_turnovers_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "ensemble"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."turnover_comms_details" ADD CONSTRAINT "turnover_comms_details_entry_id_turnover_entries_id_fk" FOREIGN KEY ("entry_id") REFERENCES "ensemble"."turnover_entries"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."turnover_entries" ADD CONSTRAINT "turnover_entries_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "ensemble"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."turnover_entries" ADD CONSTRAINT "turnover_entries_application_id_applications_id_fk" FOREIGN KEY ("application_id") REFERENCES "ensemble"."applications"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."turnover_inc_details" ADD CONSTRAINT "turnover_inc_details_entry_id_turnover_entries_id_fk" FOREIGN KEY ("entry_id") REFERENCES "ensemble"."turnover_entries"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."turnover_mim_details" ADD CONSTRAINT "turnover_mim_details_entry_id_turnover_entries_id_fk" FOREIGN KEY ("entry_id") REFERENCES "ensemble"."turnover_entries"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."turnover_rfc_details" ADD CONSTRAINT "turnover_rfc_details_entry_id_turnover_entries_id_fk" FOREIGN KEY ("entry_id") REFERENCES "ensemble"."turnover_entries"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."turnover_app_assignment_groups" ADD CONSTRAINT "turnover_app_assignment_groups_application_id_applications_id_fk" FOREIGN KEY ("application_id") REFERENCES "ensemble"."applications"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."turnover_app_cmdb_cis" ADD CONSTRAINT "turnover_app_cmdb_cis_application_id_applications_id_fk" FOREIGN KEY ("application_id") REFERENCES "ensemble"."applications"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."turnover_itsm_records" ADD CONSTRAINT "turnover_itsm_records_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "ensemble"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."turnover_itsm_records" ADD CONSTRAINT "turnover_itsm_records_application_id_applications_id_fk" FOREIGN KEY ("application_id") REFERENCES "ensemble"."applications"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ensemble"."turnover_settings" ADD CONSTRAINT "turnover_settings_team_id_teams_id_fk" FOREIGN KEY ("team_id") REFERENCES "ensemble"."teams"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
CREATE UNIQUE INDEX "app_group_membership_unique_idx" ON "ensemble"."application_group_memberships" USING btree ("group_id","application_id");--> statement-breakpoint
CREATE INDEX "app_group_membership_group_id_idx" ON "ensemble"."application_group_memberships" USING btree ("group_id");--> statement-breakpoint
CREATE INDEX "app_group_membership_app_id_idx" ON "ensemble"."application_group_memberships" USING btree ("application_id");--> statement-breakpoint
CREATE INDEX "app_group_membership_order_idx" ON "ensemble"."application_group_memberships" USING btree ("group_id","display_order");--> statement-breakpoint
CREATE INDEX "app_groups_team_id_idx" ON "ensemble"."application_groups" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "app_groups_display_order_idx" ON "ensemble"."application_groups" USING btree ("team_id","display_order");--> statement-breakpoint
CREATE INDEX "app_groups_is_enabled_idx" ON "ensemble"."application_groups" USING btree ("team_id","is_enabled");--> statement-breakpoint
CREATE INDEX "link_categories_team_id_idx" ON "ensemble"."link_categories" USING btree ("team_id");--> statement-breakpoint
CREATE UNIQUE INDEX "link_categories_team_name_idx" ON "ensemble"."link_categories" USING btree ("team_id","name");--> statement-breakpoint
CREATE INDEX "links_team_id_idx" ON "ensemble"."links" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "links_user_email_idx" ON "ensemble"."links" USING btree ("user_email");--> statement-breakpoint
CREATE INDEX "links_application_id_idx" ON "ensemble"."links" USING btree ("application_id");--> statement-breakpoint
CREATE INDEX "links_category_id_idx" ON "ensemble"."links" USING btree ("category_id");--> statement-breakpoint
CREATE INDEX "links_visibility_idx" ON "ensemble"."links" USING btree ("visibility");--> statement-breakpoint
CREATE INDEX "scorecard_availability_entry_id_idx" ON "ensemble"."scorecard_availability" USING btree ("scorecard_entry_id");--> statement-breakpoint
CREATE UNIQUE INDEX "scorecard_availability_entry_year_month_idx" ON "ensemble"."scorecard_availability" USING btree ("scorecard_entry_id","year","month");--> statement-breakpoint
CREATE INDEX "scorecard_availability_year_idx" ON "ensemble"."scorecard_availability" USING btree ("year");--> statement-breakpoint
CREATE INDEX "scorecard_entries_application_id_idx" ON "ensemble"."scorecard_entries" USING btree ("application_id");--> statement-breakpoint
CREATE UNIQUE INDEX "scorecard_entries_identifier_idx" ON "ensemble"."scorecard_entries" USING btree ("scorecard_identifier");--> statement-breakpoint
CREATE INDEX "scorecard_entries_name_idx" ON "ensemble"."scorecard_entries" USING btree ("name");--> statement-breakpoint
CREATE INDEX "scorecard_publish_status_team_id_idx" ON "ensemble"."scorecard_publish_status" USING btree ("team_id");--> statement-breakpoint
CREATE UNIQUE INDEX "scorecard_publish_status_team_year_month_idx" ON "ensemble"."scorecard_publish_status" USING btree ("team_id","year","month");--> statement-breakpoint
CREATE INDEX "scorecard_publish_status_is_published_idx" ON "ensemble"."scorecard_publish_status" USING btree ("is_published");--> statement-breakpoint
CREATE INDEX "scorecard_volume_entry_id_idx" ON "ensemble"."scorecard_volume" USING btree ("scorecard_entry_id");--> statement-breakpoint
CREATE UNIQUE INDEX "scorecard_volume_entry_year_month_idx" ON "ensemble"."scorecard_volume" USING btree ("scorecard_entry_id","year","month");--> statement-breakpoint
CREATE INDEX "scorecard_volume_year_idx" ON "ensemble"."scorecard_volume" USING btree ("year");--> statement-breakpoint
CREATE INDEX "applications_team_id_idx" ON "ensemble"."applications" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "applications_status_idx" ON "ensemble"."applications" USING btree ("status");--> statement-breakpoint
CREATE INDEX "applications_tla_idx" ON "ensemble"."applications" USING btree ("tla");--> statement-breakpoint
CREATE INDEX "applications_tier_idx" ON "ensemble"."applications" USING btree ("tier");--> statement-breakpoint
CREATE INDEX "applications_life_cycle_status_idx" ON "ensemble"."applications" USING btree ("life_cycle_status");--> statement-breakpoint
CREATE INDEX "applications_asset_id_idx" ON "ensemble"."applications" USING btree ("asset_id");--> statement-breakpoint
CREATE INDEX "applications_sync_status_idx" ON "ensemble"."applications" USING btree ("central_api_sync_status");--> statement-breakpoint
CREATE INDEX "applications_team_status_idx" ON "ensemble"."applications" USING btree ("team_id","status");--> statement-breakpoint
CREATE INDEX "applications_team_status_created_idx" ON "ensemble"."applications" USING btree ("team_id","status","created_at");--> statement-breakpoint
CREATE INDEX "applications_name_idx" ON "ensemble"."applications" USING btree ("application_name");--> statement-breakpoint
CREATE INDEX "team_reg_status_idx" ON "ensemble"."team_registration_requests" USING btree ("status");--> statement-breakpoint
CREATE INDEX "team_reg_requested_by_idx" ON "ensemble"."team_registration_requests" USING btree ("requested_by");--> statement-breakpoint
CREATE INDEX "team_reg_requested_at_idx" ON "ensemble"."team_registration_requests" USING btree ("requested_at");--> statement-breakpoint
CREATE INDEX "team_reg_status_requested_at_idx" ON "ensemble"."team_registration_requests" USING btree ("status","requested_at");--> statement-breakpoint
CREATE INDEX "team_reg_team_name_idx" ON "ensemble"."team_registration_requests" USING btree ("team_name");--> statement-breakpoint
CREATE UNIQUE INDEX "teams_team_name_idx" ON "ensemble"."teams" USING btree ("team_name");--> statement-breakpoint
CREATE INDEX "teams_contact_email_idx" ON "ensemble"."teams" USING btree ("contact_email");--> statement-breakpoint
CREATE INDEX "teams_is_active_idx" ON "ensemble"."teams" USING btree ("is_active");--> statement-breakpoint
CREATE INDEX "teams_user_group_idx" ON "ensemble"."teams" USING btree ("user_group");--> statement-breakpoint
CREATE INDEX "finalized_turnovers_team_id_idx" ON "ensemble"."finalized_turnovers" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "finalized_turnovers_finalized_at_idx" ON "ensemble"."finalized_turnovers" USING btree ("finalized_at");--> statement-breakpoint
CREATE INDEX "finalized_turnovers_team_date_idx" ON "ensemble"."finalized_turnovers" USING btree ("team_id","finalized_at");--> statement-breakpoint
CREATE INDEX "turnover_comms_entry_id_idx" ON "ensemble"."turnover_comms_details" USING btree ("entry_id");--> statement-breakpoint
CREATE INDEX "turnover_entries_team_id_idx" ON "ensemble"."turnover_entries" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "turnover_entries_application_id_idx" ON "ensemble"."turnover_entries" USING btree ("application_id");--> statement-breakpoint
CREATE INDEX "turnover_entries_section_idx" ON "ensemble"."turnover_entries" USING btree ("section");--> statement-breakpoint
CREATE INDEX "turnover_entries_status_idx" ON "ensemble"."turnover_entries" USING btree ("status");--> statement-breakpoint
CREATE INDEX "turnover_entries_is_important_idx" ON "ensemble"."turnover_entries" USING btree ("is_important");--> statement-breakpoint
CREATE INDEX "turnover_entries_team_app_idx" ON "ensemble"."turnover_entries" USING btree ("team_id","application_id");--> statement-breakpoint
CREATE INDEX "turnover_entries_created_at_idx" ON "ensemble"."turnover_entries" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "turnover_inc_entry_id_idx" ON "ensemble"."turnover_inc_details" USING btree ("entry_id");--> statement-breakpoint
CREATE INDEX "turnover_inc_number_idx" ON "ensemble"."turnover_inc_details" USING btree ("incident_number");--> statement-breakpoint
CREATE INDEX "turnover_mim_entry_id_idx" ON "ensemble"."turnover_mim_details" USING btree ("entry_id");--> statement-breakpoint
CREATE INDEX "turnover_rfc_entry_id_idx" ON "ensemble"."turnover_rfc_details" USING btree ("entry_id");--> statement-breakpoint
CREATE INDEX "turnover_rfc_number_idx" ON "ensemble"."turnover_rfc_details" USING btree ("rfc_number");--> statement-breakpoint
CREATE INDEX "turnover_app_groups_app_id_idx" ON "ensemble"."turnover_app_assignment_groups" USING btree ("application_id");--> statement-breakpoint
CREATE INDEX "turnover_app_groups_name_idx" ON "ensemble"."turnover_app_assignment_groups" USING btree ("group_name");--> statement-breakpoint
CREATE INDEX "turnover_app_cmdb_cis_app_id_idx" ON "ensemble"."turnover_app_cmdb_cis" USING btree ("application_id");--> statement-breakpoint
CREATE INDEX "turnover_app_cmdb_cis_name_idx" ON "ensemble"."turnover_app_cmdb_cis" USING btree ("cmdb_ci_name");--> statement-breakpoint
CREATE INDEX "turnover_itsm_records_team_id_idx" ON "ensemble"."turnover_itsm_records" USING btree ("team_id");--> statement-breakpoint
CREATE INDEX "turnover_itsm_records_status_idx" ON "ensemble"."turnover_itsm_records" USING btree ("status");--> statement-breakpoint
CREATE INDEX "turnover_itsm_records_team_status_idx" ON "ensemble"."turnover_itsm_records" USING btree ("team_id","status");--> statement-breakpoint
CREATE UNIQUE INDEX "turnover_itsm_records_team_id_ext_id_unq" ON "ensemble"."turnover_itsm_records" USING btree ("team_id","external_id");