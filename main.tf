resource "mongodbatlas_project" "this" {
  count = var.project_id == null ? 1 : 0

  name   = var.name
  org_id = var.org_id

  project_owner_id = var.project_owner_id

  is_collect_database_specifics_statistics_enabled        = var.project_settings.is_collect_database_specifics_enabled
  is_data_explorer_enabled                                = var.project_settings.is_data_explorer_enabled
  is_extended_storage_sizes_enabled                       = var.project_settings.is_extended_storage_sizes_enabled
  is_performance_advisor_enabled                          = var.project_settings.is_performance_advisor_enabled
  is_realtime_performance_panel_enabled                   = var.project_settings.is_realtime_performance_panel_enabled
  is_schema_advisor_enabled                               = var.project_settings.is_schema_advisor_enabled
  is_cluster_ai_assistant_enabled                         = local.is_cluster_ai_assistant_enabled
  is_data_explorer_gen_ai_features_enabled                = local.is_data_explorer_gen_ai_features_enabled
  is_data_explorer_gen_ai_sample_document_passing_enabled = local.is_data_explorer_gen_ai_sample_document_passing_enabled
  is_native_reranking_enabled                             = local.is_native_reranking_enabled

  with_default_alerts_settings = var.with_default_alerts_settings
  region_usage_restrictions    = var.region_usage_restrictions

  dynamic "limits" {
    for_each = var.limits
    content {
      name  = limits.key
      value = limits.value
    }
  }

  tags = var.tags

  lifecycle {
    ignore_changes = [teams]
  }
}

data "mongodbatlas_project" "this" {
  count      = var.project_id != null ? 1 : 0
  project_id = var.project_id
}

moved {
  from = mongodbatlas_project.this
  to   = mongodbatlas_project.this[0]
}

locals {
  recommended = var.default_feature_set == "RECOMMENDED"

  is_cluster_ai_assistant_enabled                         = local.recommended ? coalesce(var.project_settings.is_cluster_ai_assistant_enabled, true) : var.project_settings.is_cluster_ai_assistant_enabled
  is_data_explorer_gen_ai_features_enabled                = local.recommended ? coalesce(var.project_settings.is_data_explorer_gen_ai_features_enabled, true) : var.project_settings.is_data_explorer_gen_ai_features_enabled
  is_data_explorer_gen_ai_sample_document_passing_enabled = local.recommended ? coalesce(var.project_settings.is_data_explorer_gen_ai_sample_document_passing_enabled, true) : var.project_settings.is_data_explorer_gen_ai_sample_document_passing_enabled
  is_native_reranking_enabled                             = local.recommended ? coalesce(var.project_settings.is_native_reranking_enabled, true) : var.project_settings.is_native_reranking_enabled

  project_id            = var.project_id != null ? var.project_id : mongodbatlas_project.this[0].id
  project_created_at    = var.project_id != null ? data.mongodbatlas_project.this[0].created : mongodbatlas_project.this[0].created
  project_cluster_count = var.project_id != null ? data.mongodbatlas_project.this[0].cluster_count : mongodbatlas_project.this[0].cluster_count

  ip_access_list_entries = var.ip_access_list
  ip_access_list_enabled = length(var.ip_access_list) > 0

  maintenance_window_enabled = var.maintenance_window.enabled

  log_integration_datadog = var.log_integration != null ? coalesce(var.log_integration.datadog, []) : []
  log_integration_splunk  = var.log_integration != null ? coalesce(var.log_integration.splunk, []) : []
  log_integration_otel    = var.log_integration != null ? coalesce(var.log_integration.otel, []) : []
  log_integration_enabled = length(local.log_integration_datadog) > 0 || length(local.log_integration_splunk) > 0 || length(local.log_integration_otel) > 0

  # try() instead of null checks and coalesce(): those mark the whole list as sensitive when an entry
  # holds a sensitive header value or client secret, which hides every attribute in the plan and
  # makes the metric_integration output sensitive. The submodule turns null lists into empty lists.
  metric_integration_custom    = try(var.metric_integration.custom, null)
  metric_integration_datadog   = try(var.metric_integration.datadog, null)
  metric_integration_dynatrace = try(var.metric_integration.dynatrace, null)
  metric_integration_new_relic = try(var.metric_integration.new_relic, null)
  metric_integration_enabled   = try(length(local.metric_integration_custom), 0) > 0 || try(length(local.metric_integration_datadog), 0) > 0 || try(length(local.metric_integration_dynatrace), 0) > 0 || try(length(local.metric_integration_new_relic), 0) > 0

  bcp_enabled = var.backup_compliance_policy != null
}

module "ip_access_list" {
  source = "./modules/ip_access_list"
  count  = local.ip_access_list_enabled ? 1 : 0

  project_id = local.project_id
  entries    = local.ip_access_list_entries
}

module "maintenance_window" {
  source = "./modules/maintenance_window"
  count  = local.maintenance_window_enabled ? 1 : 0

  project_id              = local.project_id
  day_of_week             = var.maintenance_window.day_of_week
  hour_of_day             = var.maintenance_window.hour_of_day
  auto_defer              = var.maintenance_window.auto_defer
  auto_defer_once_enabled = var.maintenance_window.auto_defer_once_enabled
  protected_hours         = var.maintenance_window.protected_hours
}

module "backup_compliance_policy" {
  source = "./modules/backup_compliance_policy"
  count  = local.bcp_enabled ? 1 : 0

  project_id                 = local.project_id
  authorized_email           = var.backup_compliance_policy.authorized_email
  authorized_user_first_name = var.backup_compliance_policy.authorized_user_first_name
  authorized_user_last_name  = var.backup_compliance_policy.authorized_user_last_name
  copy_protection_enabled    = var.backup_compliance_policy.copy_protection_enabled
  encryption_at_rest_enabled = var.backup_compliance_policy.encryption_at_rest_enabled
  pit_enabled                = var.backup_compliance_policy.pit_enabled
  restore_window_days        = var.backup_compliance_policy.restore_window_days
  policy_items               = var.backup_compliance_policy.policy_items
  skip_default_policy_items  = var.backup_compliance_policy.skip_default_policy_items
}

module "log_integration" {
  source = "./modules/log_integration"
  count  = local.log_integration_enabled ? 1 : 0

  project_id = local.project_id
  datadog    = local.log_integration_datadog
  splunk     = local.log_integration_splunk
  otel       = local.log_integration_otel
}

module "metric_integration" {
  source = "./modules/metric_integration"
  count  = local.metric_integration_enabled ? 1 : 0

  project_id = local.project_id
  custom     = local.metric_integration_custom
  datadog    = local.metric_integration_datadog
  dynatrace  = local.metric_integration_dynatrace
  new_relic  = local.metric_integration_new_relic
}
