resource "mongodbatlas_metric_integration" "custom" {
  count            = length(var.custom)
  project_id       = var.project_id
  integration_type = "OTEL"
  provider_type    = "CUSTOM"
  # can() instead of a null check: comparing an oauth object that holds a sensitive client_secret
  # to null gives a sensitive result, which would hide auth_type in the plan.
  auth_type = can(var.custom[count.index].oauth.client_id) ? "OAUTH2" : "HEADER"

  metric_selection        = var.custom[count.index].metric_selection
  aggregation_temporality = var.custom[count.index].aggregation_temporality
  endpoint                = var.custom[count.index].endpoint
  headers                 = var.custom[count.index].headers
  oauth                   = var.custom[count.index].oauth
}

resource "mongodbatlas_metric_integration" "datadog" {
  count            = length(var.datadog)
  project_id       = var.project_id
  integration_type = "OTEL"
  provider_type    = "DATADOG"
  auth_type        = "HEADER"

  metric_selection        = var.datadog[count.index].metric_selection
  aggregation_temporality = var.datadog[count.index].aggregation_temporality
  endpoint                = var.datadog[count.index].endpoint
  headers                 = var.datadog[count.index].headers
}

resource "mongodbatlas_metric_integration" "dynatrace" {
  count            = length(var.dynatrace)
  project_id       = var.project_id
  integration_type = "OTEL"
  provider_type    = "DYNATRACE"
  auth_type        = "HEADER"

  metric_selection        = var.dynatrace[count.index].metric_selection
  aggregation_temporality = var.dynatrace[count.index].aggregation_temporality
  endpoint                = var.dynatrace[count.index].endpoint
  headers                 = var.dynatrace[count.index].headers
}

resource "mongodbatlas_metric_integration" "new_relic" {
  count            = length(var.new_relic)
  project_id       = var.project_id
  integration_type = "OTEL"
  provider_type    = "NEW_RELIC"
  auth_type        = "HEADER"

  metric_selection        = var.new_relic[count.index].metric_selection
  aggregation_temporality = var.new_relic[count.index].aggregation_temporality
  endpoint                = var.new_relic[count.index].endpoint
  headers                 = var.new_relic[count.index].headers
}
