## (Unreleased)

## 1.1.0 (December 18, 2026)

NOTES:

* provider/mongodbatlas: Requires minimum version 2.20.0 for metric integration OAuth support ([#92](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/92))
* provider/mongodbatlas: Requires minimum version 2.22.0 for Atlas Home Page AI assistant support ([#91](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/91))

ENHANCEMENTS:

* example/all_enabled: Adds a metric integration that authenticates with OAuth ([#92](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/92))
* example/metric_integration_datadog: Demonstrates how to export Atlas metrics to Datadog through its OTLP metrics endpoint ([#92](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/92))
* example/metric_integration_otel: Demonstrates how to export Atlas metrics to OTLP endpoints with header and OAuth authentication ([#92](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/92))
* output/metric_integration: Adds metric integration IDs, integration types, provider types, metric selections, and JWKS URIs ([#92](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/92))
* submodule/metric_integration: Adds metric integration submodule for exporting Atlas metrics to OpenTelemetry (OTLP) endpoints, such as Datadog, Dynatrace, New Relic, or your own OTel collector, via mongodbatlas_metric_integration ([#92](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/92))
* variable/default_feature_set: Enables is_atlas_home_page_ai_assistant_enabled by default in RECOMMENDED mode ([#91](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/91))
* variable/metric_integration: Adds metric integration support for exporting Atlas metrics to OpenTelemetry (OTLP) endpoints, such as Datadog, Dynatrace, New Relic, or your own OTel collector ([#92](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/92))
* variable/project_settings: Adds project setting for enabling the MongoDB Assistant on the Atlas Home Page ([#91](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/91))

## 1.0.0 (October 28, 2026)

BUG FIXES:

* module: Shortens plan snapshot paths so Windows can clone the module without exceeding the path length limit ([#78](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/78))

## 0.3.1 (August 19, 2026)

BUG FIXES:

* module: Strips double quotes from plan snapshot filenames so Windows can clone the repository ([#68](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/68))

## 0.3.0 (August 19, 2026)

NOTES:

* provider/mongodbatlas: Requires minimum version 2.14.0 for project AI settings support ([#63](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/63))
* provider/mongodbatlas: Requires minimum version 2.15.0 for native reranking support ([#66](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/66))
* terraform: Requires minimum version 1.10 to align with the MongoDB Atlas provider compatibility matrix ([#63](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/63))

ENHANCEMENTS:

* variable/default_feature_set: Enables is_cluster_ai_assistant_enabled by default in RECOMMENDED mode ([#69](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/69))
* variable/default_feature_set: Enables is_data_explorer_gen_ai_features_enabled by default in RECOMMENDED mode ([#69](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/69))
* variable/default_feature_set: Enables is_data_explorer_gen_ai_sample_document_passing_enabled by default in RECOMMENDED mode ([#69](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/69))
* variable/default_feature_set: Enables is_native_reranking_enabled by default in RECOMMENDED mode ([#69](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/69))
* variable/project_settings: Adds project setting for enabling gen AI features in the Data Explorer ([#52](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/52))
* variable/project_settings: Adds project setting for enabling native reranking ([#54](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/54))
* variable/project_settings: Adds project setting for enabling passing of sample field values with gen AI in the Data Explorer ([#52](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/52))
* variable/project_settings: Adds project setting for enabling the AI Cluster Assistant ([#52](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/52))

BUG FIXES:

* submodule/maintenance_window: Handles null protected_hours with Terraform 1.10 ([#63](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/63))

## 0.2.0 (May 13, 2026)

BREAKING CHANGES:

* variable/ip_access_list: Adds validation that rejects allow-all entries ("0.0.0.0/0" & "::/0"), suppressible via skip_allow_all_validation ([#31](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/31))
* variable/tags: Changes default from `{}` to `null` to prevent plan diff on import ([#23](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/23))
* variable/with_default_alerts_settings: Changes default from `true` to `false`. If using the default value, set `with_default_alerts_settings = true` explicitly to avoid a plan error ([#24](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/24))

NOTES:

* module: Changes the project resource address from `mongodbatlas_project.this` to `mongodbatlas_project.this[0]`. No action required, a `moved` block handles this automatically ([#25](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/25))
* provider/mongodbatlas: Requires minimum version 2.8.0 for mongodbatlas_log_integration resource support ([#28](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/28))

ENHANCEMENTS:

* examples/alerts: Demonstrates how to create alerts for a module-managed project ([#26](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/26))
* examples/all_disabled: Demonstrates how to create a project with all features disabled ([#35](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/35))
* examples/all_enabled: Demonstrates how to create a project with all features enabled ([#35](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/35))
* examples/bcp_cluster_destroy: Demonstrates how to destroy a cluster when a Backup Compliance Policy is active ([#37](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/37))
* examples/log_integration: Demonstrates how to export Atlas logs to Datadog, Splunk and OpenTelemetry collectors ([#33](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/33))
* examples/reference_mode: Demonstrates how to manage standalone resources of an existing Atlas project without managing the project resource ([#34](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/34))
* module: Ignores `teams` attribute on project resource as it is deprecated and not module-managed ([#23](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/23))
* submodule/backup_compliance_policy: Adds backup compliance policy submodule to manage `mongodbatlas_backup_compliance_policy` with Architecture Center defaults ([#30](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/30))
* submodule/log_integration: Adds log integration submodule for exporting Atlas logs to Datadog, Splunk, and/or OTel collectors via mongodbatlas_log_integration ([#28](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/28))
* variable/backup_compliance_policy: Adds backup compliance policy support with Architecture Center defaults ([#30](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/30))
* variable/default_feature_set: Adds mechanism to control which module features with default values are automatically enabled ([#27](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/27))
* variable/log_integration: Adds log integration support for exporting Atlas logs to Datadog, Splunk, and/or OTel collectors ([#28](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/28))
* variable/project_id: Adds reference mode support. When set, the module manages standalone resources for an existing Atlas project without managing the project resource ([#25](https://github.com/terraform-mongodbatlas-modules/terraform-mongodbatlas-project/pull/25))

## 0.1.0 (January 29, 2026)

NOTES:

* module: Initial version
