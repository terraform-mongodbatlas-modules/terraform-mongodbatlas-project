# MongoDB Atlas Project Terraform Module

Use this Terraform module to create and manage MongoDB Atlas projects with configurable settings, access controls, backup compliance policies, and log and metric integrations. The module includes recommended defaults based on MongoDB best practices. This module is officially maintained by MongoDB. For questions, open a support request or a [GitHub issue](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/issues).

<!-- BEGIN_TOC -->
<!-- @generated
WARNING: This section is auto-generated. Do not edit directly.
Changes will be overwritten when documentation is regenerated.
Run 'just gen-readme' to regenerate. -->
- [Module Commitment](#module-commitment)
- [Examples](#examples)
- [Requirements](#requirements)
- [Providers](#providers)
- [Resources](#resources)
- [Project Management](#project-management)
- [Project Settings](#project-settings)
- [Project Limits](#project-limits)
- [Maintenance Window](#maintenance-window)
- [IP Access List](#ip-access-list)
- [Backup Compliance Policy](#backup-compliance-policy)
- [Log Integration](#log-integration)
- [Metric Integration](#metric-integration)
- [Optional Variables](#optional-variables)
- [Outputs](#outputs)
- [FAQ](#faq)
- [License](#license)
<!-- END_TOC -->

## Module Commitment

MongoDB formally supports this module, including bug fixes, security patches, and backward-compatible enhancements. The v1 release carries a two-year stability commitment: no breaking changes through October 2028 (at the earliest).

The module tracks MongoDB Atlas provider releases and adopts each new provider major after a stabilization period following general availability. Before adopting, we test the new provider major against the latest supported minor version of the module. Adopting a provider major does not rename or remove module variables or change defaults. You can move to a new provider major on your current module minor version without changing your configuration.

**Note:** This module defaults to `default_feature_set = "RECOMMENDED"`. In `RECOMMENDED` mode, future module features that include defaults and require no additional input are automatically activated when you upgrade the module version. Set `default_feature_set = "STANDARD"` to opt out: new features are never automatically activated, and minor version upgrades do not introduce plan changes. See [default_feature_set](#default_feature_set) for details.

<!-- BEGIN_TABLES -->
<!-- @generated
WARNING: This section is auto-generated. Do not edit directly.
Changes will be overwritten when documentation is regenerated.
Run 'just gen-readme' to regenerate. -->
## Examples

The following examples show common configurations you can copy and adapt. Start with the [basic example](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/basic) for a minimal setup. To manage features on an existing Atlas project without taking over the project resource, see the [reference mode example](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/reference_mode).


Feature | Name
--- | ---
Reference Mode | [Reference Mode (Existing Project)](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/reference_mode)
Basic Project Setup | [Basic Project with Settings and Limits](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/basic)
Production Baseline | [Production Secure Baseline with Maintenance Window](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/prod_secure_baseline)
Alert Configuration | [Alert Configuration for a Module-managed Project](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/alerts)
Log Integration | [Log Integration with Datadog, Splunk, and OTel](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/log_integration)
Metric Integration | [Metric Integration with Datadog (OTel)](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/metric_integration_datadog)
Metric Integration | [Metric Integration with OTel Endpoints](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/metric_integration_otel)
All Features Enabled | [All Features Enabled](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/all_enabled)
All Features Disabled | [All Features Disabled](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/all_disabled)
Cluster Destruction with BCP | [Cluster Destruction with Backup Compliance Policy (BCP)](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/bcp_cluster_destroy)

<!-- END_TABLES -->
<!-- BEGIN_TF_DOCS -->
<!-- @generated
WARNING: This section is auto-generated by terraform-docs. Do not edit directly.
Changes will be overwritten when documentation is regenerated.
Run 'just docs' to regenerate.
-->
## Requirements

The following requirements are needed by this module:

- <a name="requirement_terraform"></a> [terraform](https://developer.hashicorp.com/terraform/install) (>= 1.10)

- <a name="requirement_mongodbatlas"></a> [mongodbatlas](https://registry.terraform.io/providers/mongodb/mongodbatlas/latest/docs) (~> 2.22)

## Providers

The following providers are used by this module:

- <a name="provider_mongodbatlas"></a> [mongodbatlas](https://registry.terraform.io/providers/mongodb/mongodbatlas/latest/docs) (~> 2.22)

## Resources

The following resources are used by this module:

- [mongodbatlas_project.this](https://registry.terraform.io/providers/mongodb/mongodbatlas/latest/docs/resources/project) (resource)
- [mongodbatlas_project.this](https://registry.terraform.io/providers/mongodb/mongodbatlas/latest/docs/data-sources/project) (data source)

<!-- BEGIN_TF_INPUTS_RAW -->
<!-- @generated
WARNING: This grouped inputs section is auto-generated. Do not edit directly.
Changes will be overwritten when documentation is regenerated.
Run 'just docs' to regenerate.
-->
## Project Management

The module operates in two modes depending on whether `project_id` is set:
- **Managed mode**: set `name` and `org_id`. The module creates and owns the Atlas project resource.
- **Reference mode**: set `project_id`. The module skips project creation and manages only standalone resources (maintenance window, IP access list, backup compliance policy, log integrations, metric integrations) against an existing project.

**Required Atlas role:** `Organization Project Creator` to create a new project (Managed mode).

### name

Name of the MongoDB Atlas project. Required when project_id is not set.

Type: `string`

Default: `null`

### org_id

ID of the MongoDB Atlas organization. Required when project_id is not set.

Type: `string`

Default: `null`

### project_id

ID of an existing Atlas project. When set, the module operates in reference mode: the project resource is not created and only standalone resources are managed.

Type: `string`

Default: `null`


## Project Settings

Configures Atlas project feature settings and ownership. Managed mode only.

**Required Atlas role:** `Project Owner`.

### project_settings

Optional Atlas project feature settings. Unset values do not override Atlas defaults.

Type:

```hcl
object({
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
  is_atlas_home_page_ai_assistant_enabled                 = optional(bool)
})
```

Default: `{}`

### project_owner_id

Unique 24-hexadecimal digit string that identifies the Atlas user account with the Project Owner role on the specified project.

Type: `string`

Default: `null`

### with_default_alerts_settings

Flag that indicates whether to create the project with default alert settings.

Type: `bool`

Default: `false`

### region_usage_restrictions

Set to `GOV_REGIONS_ONLY` to restrict project to government regions. Defaults to standard regions. Cannot mix government and standard regions in the same project. See [MongoDB Atlas for Government](https://www.mongodb.com/docs/atlas/government/api/#creating-a-project).

Type: `string`

Default: `null`


## Project Limits

Configures project resource limits. Managed mode only. See the [Atlas project limits documentation](https://www.mongodb.com/docs/atlas/reference/api-resources-spec/v2/#tag/Projects/operation/setProjectLimit) for details.

**Required Atlas role:** `Project Owner`.

### limits

Optional Atlas project limits keyed by limit name. Limit name is the key, value is the limit value.
See the [Atlas project limits documentation](https://www.mongodb.com/docs/atlas/reference/api-resources-spec/v2/#tag/Projects/operation/setProjectLimit) for available limit names.

For example,

```hcl
limits = {
  "atlas.project.deployment.clusters" = 100
}
```

Type: `map(number)`

Default: `{}`


## Maintenance Window

The maintenance window controls when Atlas performs scheduled maintenance. In most cases, Atlas runs maintenance in a rolling manner to preserve cluster availability — manual configuration is optional.

To temporarily defer a scheduled maintenance event, use the Atlas CLI or API. See [`atlas maintenanceWindows defer`](https://www.mongodb.com/docs/atlas/cli/current/command/atlas-maintenanceWindows-defer/) for details.

**Required Atlas role:** `Project Owner`.

### maintenance_window

Maintenance window configuration for the Atlas project.
- Typically, you don't need to manually configure a maintenance window. Atlas performs maintenance automatically in a rolling manner to preserve continuous availability for resilient applications. See [Cluster Maintenance Window](https://www.mongodb.com/docs/atlas/tutorial/cluster-maintenance-window/) in the MongoDB Atlas documentation for more information.
- To temporarily defer maintenance, use the Atlas CLI/API. See [Atlas `maintenanceWindows` defer](https://www.mongodb.com/docs/atlas/cli/current/command/atlas-maintenanceWindows-defer/#atlas-maintenancewindows-defer) in the MongoDB Atlas documentation for more information.

Type:

```hcl
object({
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
```

Default:

```json
{
  "enabled": false
}
```


## IP Access List

The IP access list controls which IP addresses and CIDR blocks can connect to the Atlas project. Each entry maps to a CIDR block, a single IP address, or an AWS security group ID.

Entries with source `0.0.0.0/0` or `::/0` are blocked by default. Set `skip_allow_all_validation = true` on the entry to suppress this check.

**Required Atlas role:** `Project Network Access Manager`.

### ip_access_list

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

Type:

```hcl
list(object({
  source                    = string
  comment                   = optional(string)
  skip_allow_all_validation = optional(bool, false)
}))
```

Default: `[]`


## Backup Compliance Policy

The Backup Compliance Policy (BCP) enforces minimum backup retention requirements across all clusters in the project. [Architecture Center recommended](https://www.mongodb.com/docs/atlas/architecture/current/backups/) policy items are applied by default and can be overridden per frequency type or disabled entirely via `skip_default_policy_items`.
To destroy clusters when a BCP is active, see the [Cluster Destruction with BCP example](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/bcp_cluster_destroy).

**IMPORTANT:** Once a Backup Compliance Policy is enabled, no user, regardless of role, can disable the Backup Compliance Policy via Terraform, or any other method, without contacting MongoDB Support. See [Backup Compliance Policy Prohibited Actions and Considerations](https://www.mongodb.com/docs/atlas/backup/cloud-backup/backup-compliance-policy/#configure-a-backup-compliance-policy).

**Required Atlas role:** `Project Owner`.

### backup_compliance_policy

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

Type:

```hcl
object({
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
```

Default: `null`


## Log Integration

Log integration exports Atlas operational and audit logs to Datadog, Splunk, or OpenTelemetry collectors. For CSP integrations, use the respective MongoDB Atlas module instead: [AWS](https://registry.terraform.io/modules/terraform-mongodbatlas-modules/atlas-aws), [Azure](https://registry.terraform.io/modules/terraform-mongodbatlas-modules/atlas-azure), or [GCP](https://registry.terraform.io/modules/terraform-mongodbatlas-modules/atlas-gcp).

**Required Atlas role:** `Project Owner`.

### log_integration

Log integration configuration for exporting Atlas logs to Datadog, Splunk, and/or OTel collectors.
For CSP integrations (AWS, Azure & GCP), use their respective MongoDB Atlas modules.

Each list entry creates one `mongodbatlas_log_integration` resource of the corresponding list type.
`log_types` is always required - valid values: MONGOD, MONGOS, MONGOD_AUDIT, MONGOS_AUDIT.

Type-specific fields:
- `datadog`: `api_key` (sensitive) and `region` (US1, US3, US5, EU, AP1, AP2, US1_FED).
- `splunk`: `hec_token` (sensitive) and `hec_url`.
- `otel`: `endpoint` and `headers` (sensitive, max 10 headers and 2 KB).

Type:

```hcl
object({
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
```

Default: `null`


## Metric Integration

Metric integration exports Atlas metrics to OpenTelemetry (OTLP) endpoints, such as Datadog, Dynatrace, New Relic, or your own OTel collector. See [OTel Integration](https://www.mongodb.com/docs/atlas/tutorial/otel-integration/) in the MongoDB Atlas documentation for more information.

To get started, see the [Datadog example](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/metric_integration_datadog) and the [OTel endpoints example](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/metric_integration_otel).

When an integration authenticates with `headers`, Atlas sends a test metric to the endpoint on create and update. The apply fails if the endpoint is unreachable or rejects the request.

**Required Atlas role:** `Project Owner`.

### metric_integration

Metric integration configuration for exporting Atlas metrics to OpenTelemetry (OTLP) endpoints, such as Datadog, Dynatrace, New Relic, or your own OTel collector.

Each list entry creates one `mongodbatlas_metric_integration` resource of the corresponding list type.

`otel` fields:
- `metric_selection` (required): metric categories to export - valid values: ATLAS_STREAM_PROCESSING, DB_STATS, HARDWARE_METRICS, MONGODB_METRICS, QUERY_SHAPE_INSIGHTS, SEARCH_METRICS, SHARDING_METRICS.
- `aggregation_temporality` (required): DELTA or CUMULATIVE.
- `endpoint` (required): HTTPS URL of the OTLP metrics endpoint.
- `provider_type` (optional): CUSTOM (default), DATADOG, DYNATRACE, or NEW_RELIC. CUSTOM accepts any OTLP endpoint. The other values make Atlas check the endpoint against the provider's OTLP URL format and require exactly one header. DATADOG accepts only DELTA.
- Authentication: either `headers` (sensitive, max 10 headers and 2 KB) or `oauth`, not both.

Atlas allows at most two CUSTOM integrations and one each of DATADOG, DYNATRACE, and NEW_RELIC per project.

`oauth` fields:
- `client_auth_method` (CLIENT_SECRET or PRIVATE_KEY_JWT), `client_id`, and `token_endpoint` are required.
- `client_secret` (sensitive) is required for CLIENT_SECRET and rejected for PRIVATE_KEY_JWT.
- `scopes` and `token_request_params` are optional.
- For PRIVATE_KEY_JWT, register the `jwks_uri` returned in the `metric_integration` output with your identity provider.

Type:

```hcl
object({
  otel = optional(list(object({
    metric_selection        = set(string)
    aggregation_temporality = string
    endpoint                = string
    provider_type           = optional(string, "CUSTOM")
    headers                 = optional(list(object({ name = string, value = string })))
    oauth = optional(object({
      client_auth_method   = string
      client_id            = string
      token_endpoint       = string
      client_secret        = optional(string)
      scopes               = optional(set(string))
      token_request_params = optional(map(string))
    }))
  })), [])
})
```

Default: `null`


## Optional Variables

### default_feature_set

Controls which module features with default values are automatically enabled.

- **`RECOMMENDED`** (default): features that have module defaults and do not require additional
  customer input are automatically enabled. Upgrading the module version adopts new best
  practices without any configuration changes. Minor version upgrades may introduce plan changes (new resources).
- **`STANDARD`**: features with module defaults are not automatically enabled. Only Atlas
  defaults apply. Minor version upgrades do not introduce plan changes.

Type: `string`

Default: `"RECOMMENDED"`

### tags

Map of tags to assign to the project.

Type: `map(string)`

Default: `null`

<!-- END_TF_INPUTS_RAW -->

## Outputs

The following outputs are exported:

### <a name="output_backup_compliance_policy_items"></a> [backup\_compliance\_policy\_items](#output\_backup\_compliance\_policy\_items)

Description: Effective backup compliance policy items.

### <a name="output_cluster_count"></a> [cluster\_count](#output\_cluster\_count)

Description: MongoDB Atlas project cluster count.

### <a name="output_created_at"></a> [created\_at](#output\_created\_at)

Description: MongoDB Atlas project creation time (RFC3339).

### <a name="output_id"></a> [id](#output\_id)

Description: MongoDB Atlas project ID.

### <a name="output_log_integration"></a> [log\_integration](#output\_log\_integration)

Description: Log integration IDs, types, and log types.

### <a name="output_maintenance_window"></a> [maintenance\_window](#output\_maintenance\_window)

Description: Maintenance window details.

### <a name="output_metric_integration"></a> [metric\_integration](#output\_metric\_integration)

Description: Metric integration IDs, integration types, provider types, and metric selections. `jwks_uri` is set only for integrations that use OAuth with the PRIVATE\_KEY\_JWT client authentication method.
<!-- END_TF_DOCS -->

## FAQ

### Where can I find what changed in each release?

See [CHANGELOG.md](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/CHANGELOG.md) in this repository. It lists user-facing changes, including breaking changes and migration notes, per release.

### How do I upgrade to v0.2.0?

See the [v0.1.x to v0.2.0 upgrade guide](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/docs/v0.2.0-upgrade-guide.md) for migration instructions, including breaking changes to `tags`, `with_default_alerts_settings` and `ip_access_list`.

### Can I manage alert configurations with this module?

No. Use the [`mongodbatlas_alert_configuration`](https://registry.terraform.io/providers/mongodb/mongodbatlas/latest/docs/resources/alert_configuration) provider resource directly. The [alerts example](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/examples/alerts) shows how to create alert configurations alongside the project module.

### What does `provider_meta "mongodbatlas"` do?

This block tracks module usage by updating the User-Agent header of requests to Atlas.

Example:

```text
User-Agent: terraform-provider-mongodbatlas/2.1.0 Terraform/1.13.1 module_name/project module_version/0.1.0
```

- The `provider_meta "mongodbatlas"` block does not send configuration-specific data. It sends only the module name and version for feature adoption tracking.
- Use `export TF_LOG=debug` to see API requests with headers and responses.

## License

See [LICENSE](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/blob/v1.1.0/LICENSE) for full details.
