variable "project_id" {
  type        = string
  description = "ID of an existing Atlas project. When set, the module operates in reference mode: the project resource is not created and only standalone resources are managed."
  default     = null

  validation {
    condition     = var.project_id != null || var.name != null
    error_message = "name is required when project_id is not set."
  }

  validation {
    condition     = var.project_id != null || var.org_id != null
    error_message = "org_id is required when project_id is not set."
  }

  validation {
    condition     = !(var.project_id != null && var.name != null)
    error_message = "name cannot be set when project_id is set (reference mode)."
  }

  validation {
    condition     = !(var.project_id != null && var.org_id != null)
    error_message = "org_id cannot be set when project_id is set (reference mode)."
  }

  validation {
    condition     = var.project_id == null || length(var.limits) == 0
    error_message = "limits cannot be set when project_id is set (reference mode)."
  }

  validation {
    condition     = var.project_id == null || length([for k, v in var.project_settings : k if v != null]) == 0
    error_message = "project_settings cannot be set when project_id is set (reference mode)."
  }

  validation {
    condition     = var.project_id == null || var.project_owner_id == null
    error_message = "project_owner_id cannot be set when project_id is set (reference mode)."
  }

  validation {
    condition     = var.project_id == null || var.region_usage_restrictions == null
    error_message = "region_usage_restrictions cannot be set when project_id is set (reference mode)."
  }

  validation {
    condition     = var.project_id == null || var.tags == null
    error_message = "tags cannot be set when project_id is set (reference mode)."
  }

  validation {
    condition     = var.project_id == null || var.with_default_alerts_settings == false # false is the default
    error_message = "with_default_alerts_settings cannot be set when project_id is set (reference mode)."
  }
}

variable "name" {
  type        = string
  description = "Name of the MongoDB Atlas project. Required when project_id is not set."
  default     = null
}

variable "org_id" {
  type        = string
  description = "ID of the MongoDB Atlas organization. Required when project_id is not set."
  default     = null
}

variable "project_owner_id" {
  type        = string
  description = "Unique 24-hexadecimal digit string that identifies the Atlas user account with the Project Owner role on the specified project."
  default     = null
}

variable "project_settings" {
  description = "Optional Atlas project feature settings. Unset values do not override Atlas defaults."
  type = object({
    is_schema_advisor_enabled                               = optional(bool)
    is_collect_database_specifics_enabled                   = optional(bool)
    is_data_explorer_enabled                                = optional(bool)
    is_performance_advisor_enabled                          = optional(bool)
    is_realtime_performance_panel_enabled                   = optional(bool)
    is_extended_storage_sizes_enabled                       = optional(bool)
    is_cluster_ai_assistant_enabled                         = optional(bool)
    is_data_explorer_gen_ai_features_enabled                = optional(bool)
    is_data_explorer_gen_ai_sample_document_passing_enabled = optional(bool)
    is_native_reranking_enabled                             = optional(bool)
  })
  default = {}
}

variable "limits" {
  description = <<-EOT
  Optional Atlas project limits keyed by limit name. Limit name is the key, value is the limit value.
  See the [Atlas project limits documentation](https://www.mongodb.com/docs/atlas/reference/api-resources-spec/v2/#tag/Projects/operation/setProjectLimit) for available limit names.

  For example,

  ```hcl
  limits = {
    "atlas.project.deployment.clusters" = 100
  }
  ```

  EOT

  type    = map(number)
  default = {}
}

variable "ip_access_list" {
  description = <<-EOT
  IP access list of entries for the Atlas project. Each "source" maps to one of the following: `cidrBlock`, `ipAddress`, or `awsSecurityGroup`.
  
  Note: When using AWS security group IDs, the value must be known at plan time. If you create the ID in the same `apply` command, Terraform fails.

  For example,
  
  ```hcl
  ip_access_list = [
    { source = "203.0.113.0/24", comment = "Office VPN" },
    { source = "198.51.100.10" },
    { source = "sg-0123456789abcdef0" }
  ]
  ```
  EOT

  type = list(object({
    source                    = string
    comment                   = optional(string)
    skip_allow_all_validation = optional(bool, false)
  }))

  default = []

  validation {
    condition = alltrue([
      for entry in var.ip_access_list : (
        can(cidrhost(entry.source, 0)) ||
        can(regex("^sg-[0-9a-fA-F]+$", entry.source)) ||
        can(cidrhost("${entry.source}/32", 0)) ||
        can(cidrhost("${entry.source}/128", 0))
      )
    ])
    error_message = "ip_access_list.source values must be valid CIDR blocks, IP addresses, or AWS security group IDs (sg-...)."
  }

  validation {

    condition = alltrue([
      for entry in var.ip_access_list : (entry.skip_allow_all_validation || !contains(["0.0.0.0/0", "::/0"], entry.source))
    ])
    error_message = "ip_access_list entries with source 0.0.0.0/0 or ::/0 are not allowed. Set skip_allow_all_validation = true on the entry to suppress this error."
  }
}

variable "maintenance_window" {
  description = <<-EOT
  Maintenance window configuration for the Atlas project.
  - Typically, you don't need to manually configure a maintenance window. Atlas performs maintenance automatically in a rolling manner to preserve continuous availability for resilient applications. See [Cluster Maintenance Window](https://www.mongodb.com/docs/atlas/tutorial/cluster-maintenance-window/) in the MongoDB Atlas documentation for more information.
  - To temporarily defer maintenance, use the Atlas CLI/API. See [Atlas `maintenanceWindows` defer](https://www.mongodb.com/docs/atlas/cli/current/command/atlas-maintenanceWindows-defer/#atlas-maintenancewindows-defer) in the MongoDB Atlas documentation for more information.
  EOT
  type = object({
    enabled                 = bool
    day_of_week             = optional(number)
    hour_of_day             = optional(number)
    auto_defer              = optional(bool, false)
    auto_defer_once_enabled = optional(bool, false)
    protected_hours = optional(object({
      start_hour_of_day = number
      end_hour_of_day   = number
    }))
  })
  default  = { enabled = false }
  nullable = false

  validation {
    condition = (
      !var.maintenance_window.enabled ||
      (var.maintenance_window.day_of_week != null && var.maintenance_window.hour_of_day != null)
    )
    error_message = "When maintenance_window.enabled is true, day_of_week and hour_of_day must both be set."
  }
}

variable "default_feature_set" {
  description = <<-EOT
    Controls which module features with default values are automatically enabled.

    - **`RECOMMENDED`** (default): features that have module defaults and do not require additional
      customer input are automatically enabled. Upgrading the module version adopts new best
      practices without any configuration changes. Minor version upgrades may introduce plan changes (new resources).
    - **`STANDARD`**: features with module defaults are not automatically enabled. Only Atlas
      defaults apply. Minor version upgrades do not introduce plan changes.
  EOT
  type        = string
  default     = "RECOMMENDED"

  validation {
    condition     = contains(["RECOMMENDED", "STANDARD"], var.default_feature_set)
    error_message = "Invalid value for default_feature_set. Valid values are: RECOMMENDED, STANDARD."
  }
}

variable "with_default_alerts_settings" {
  type        = bool
  description = "Flag that indicates whether to create the project with default alert settings."
  default     = false
}

variable "region_usage_restrictions" {
  type        = string
  description = "Set to `GOV_REGIONS_ONLY` to restrict project to government regions. Defaults to standard regions. Cannot mix government and standard regions in the same project. See [MongoDB Atlas for Government](https://www.mongodb.com/docs/atlas/government/api/#creating-a-project)."
  default     = null
}

variable "tags" {
  type        = map(string)
  description = "Map of tags to assign to the project."
  default     = null
}

variable "backup_compliance_policy" {
  description = <<-EOT
    Backup compliance policy configuration. When set, creates a `mongodbatlas_backup_compliance_policy` resource.
    Default policy items are applied unless disabled via `skip_default_policy_items`.
    Policy items provided in `policy_items` override the default for that frequency type.

    Valid `frequency_type` values are: "ondemand", "hourly", "daily", "weekly", "monthly" and "yearly".
    Each frequency type may appear at most once.

    Default policy items:
    - hourly: every 6 hours, retained 7 days
    - daily: every day, retained 7 days
    - weekly: every Saturday, retained 4 weeks
    - monthly: last day of month, retained 12 months
    - yearly: every December 1st, retained 1 year

    `pit_enabled` defaults to `false`. When set to `true`, `restore_window_days` is required.

    **NOTE:** Once a Backup Compliance Policy is enabled, no user, regardless of role, can disable the
    Backup Compliance Policy via Terraform, or any other method, without contacting MongoDB Support.
    See [Backup Compliance Policy Prohibited Actions and Considerations](https://www.mongodb.com/docs/atlas/backup/cloud-backup/backup-compliance-policy/#configure-a-backup-compliance-policy).
  EOT
  type = object({
    authorized_email           = string
    authorized_user_first_name = string
    authorized_user_last_name  = string

    copy_protection_enabled    = optional(bool, false)
    encryption_at_rest_enabled = optional(bool, false)
    pit_enabled                = optional(bool, false)
    restore_window_days        = optional(number)

    skip_default_policy_items = optional(bool, false)

    policy_items = optional(list(object({
      frequency_type     = string
      frequency_interval = number
      retention_unit     = string
      retention_value    = number
    })))
  })
  default = null

  validation {
    condition = var.backup_compliance_policy == null || alltrue([
      for item in coalesce(try(var.backup_compliance_policy.policy_items, null), []) :
      contains(["ondemand", "hourly", "daily", "weekly", "monthly", "yearly"], item.frequency_type)
    ])
    error_message = "backup_compliance_policy.policy_items: frequency_type must be one of: ondemand, hourly, daily, weekly, monthly, yearly."
  }

  validation {
    condition = var.backup_compliance_policy == null || alltrue([
      for t in ["ondemand", "hourly", "daily", "weekly", "monthly", "yearly"] :
      (length([for item in coalesce(try(var.backup_compliance_policy.policy_items, null), []) : item if item.frequency_type == t]) <= 1)
    ])
    error_message = "backup_compliance_policy.policy_items: each frequency type may appear at most once."
  }

  validation {
    condition     = var.backup_compliance_policy == null || !try(var.backup_compliance_policy.pit_enabled, false) || try(var.backup_compliance_policy.restore_window_days, null) != null
    error_message = "backup_compliance_policy.restore_window_days is required when pit_enabled is true."
  }
}

variable "log_integration" {
  description = <<-EOT
    Log integration configuration for exporting Atlas logs to Datadog, Splunk, and/or OTel collectors.
    For CSP integrations (AWS, Azure & GCP), use their respective MongoDB Atlas modules.

    Each list entry creates one `mongodbatlas_log_integration` resource of the corresponding list type.
    `log_types` is always required - valid values: MONGOD, MONGOS, MONGOD_AUDIT, MONGOS_AUDIT.

    Type-specific fields:
    - `datadog`: `api_key` (sensitive) and `region` (US1, US3, US5, EU, AP1, AP2, US1_FED).
    - `splunk`: `hec_token` (sensitive) and `hec_url`.
    - `otel`: `endpoint` and `headers` (sensitive, max 10 headers and 2 KB).
  EOT
  type = object({
    datadog = optional(list(object({
      log_types = set(string)
      api_key   = string
      region    = string
    })))
    splunk = optional(list(object({
      log_types = set(string)
      hec_token = string
      hec_url   = string
    })))
    otel = optional(list(object({
      log_types = set(string)
      endpoint  = string
      headers   = list(object({ name = string, value = string }))
    })))
  })
  default = null
}

variable "metric_integration" {
  description = <<-EOT
    Metric integration configuration for exporting Atlas metrics to Datadog, Dynatrace, New Relic, and/or custom OpenTelemetry (OTLP) endpoints.

    Each list entry creates one `mongodbatlas_metric_integration` resource for the provider of the corresponding list.
    Atlas allows at most two `custom` integrations and one each of `datadog`, `dynatrace`, and `new_relic` per project.

    Fields required on every entry:
    - `metric_selection`: metric categories to export - valid values: ATLAS_STREAM_PROCESSING, DB_STATS, HARDWARE_METRICS, MONGODB_METRICS, QUERY_SHAPE_INSIGHTS, SEARCH_METRICS, SHARDING_METRICS.
    - `aggregation_temporality`: DELTA or CUMULATIVE. `datadog` accepts only DELTA.
    - `endpoint`: HTTPS URL of the OTLP metrics endpoint.

    Authentication:
    - `datadog`, `dynatrace`, `new_relic`: `headers` (sensitive) with exactly one header.
    - `custom`: either `headers` (sensitive, max 10 headers and 2 KB) or `oauth`, not both.

    `oauth` fields:
    - `client_auth_method` (CLIENT_SECRET or PRIVATE_KEY_JWT), `client_id`, and `token_endpoint` are required.
    - `client_secret` (sensitive) is required for CLIENT_SECRET and rejected for PRIVATE_KEY_JWT.
    - `scopes` and `token_request_params` are optional.
    - For PRIVATE_KEY_JWT, register the `jwks_uri` returned in the `metric_integration` output with your identity provider.
  EOT
  type = object({
    custom = optional(list(object({
      metric_selection        = set(string)
      aggregation_temporality = string
      endpoint                = string
      headers                 = optional(list(object({ name = string, value = string })))
      oauth = optional(object({
        client_auth_method   = string
        client_id            = string
        token_endpoint       = string
        client_secret        = optional(string)
        scopes               = optional(set(string))
        token_request_params = optional(map(string))
      }))
    })))
    datadog = optional(list(object({
      metric_selection        = set(string)
      aggregation_temporality = string
      endpoint                = string
      headers                 = list(object({ name = string, value = string }))
    })))
    dynatrace = optional(list(object({
      metric_selection        = set(string)
      aggregation_temporality = string
      endpoint                = string
      headers                 = list(object({ name = string, value = string }))
    })))
    new_relic = optional(list(object({
      metric_selection        = set(string)
      aggregation_temporality = string
      endpoint                = string
      headers                 = list(object({ name = string, value = string }))
    })))
  })
  default = null

  validation {
    condition     = length(coalesce(try(var.metric_integration.custom, null), [])) <= 2
    error_message = "metric_integration.custom: at most two entries are allowed, the Atlas limit per project."
  }

  validation {
    condition = alltrue([
      for provider in ["datadog", "dynatrace", "new_relic"] :
      length(coalesce(try(var.metric_integration[provider], null), [])) <= 1
    ])
    error_message = "metric_integration: datadog, dynatrace, and new_relic allow at most one entry each, the Atlas limit per project."
  }

  validation {
    condition = alltrue([
      for entry in coalesce(try(var.metric_integration.custom, null), []) :
      (length(coalesce(entry.headers, [])) > 0) != (entry.oauth != null)
    ])
    error_message = "metric_integration.custom: each entry must set either headers or oauth, not both."
  }

  validation {
    condition = alltrue([
      for entry in coalesce(try(var.metric_integration.datadog, null), []) :
      entry.aggregation_temporality == "DELTA"
    ])
    error_message = "metric_integration.datadog: aggregation_temporality must be DELTA."
  }
}
