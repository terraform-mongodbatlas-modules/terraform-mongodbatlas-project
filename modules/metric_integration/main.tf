resource "mongodbatlas_metric_integration" "otel" {
  count            = length(var.otel)
  project_id       = var.project_id
  integration_type = "OTEL"
  provider_type    = var.otel[count.index].provider_type
  # can() instead of a null check: comparing an oauth object that holds a sensitive client_secret
  # to null gives a sensitive result, which would hide auth_type in the plan.
  auth_type = can(var.otel[count.index].oauth.client_id) ? "OAUTH2" : "HEADER"

  metric_selection        = var.otel[count.index].metric_selection
  aggregation_temporality = var.otel[count.index].aggregation_temporality
  endpoint                = var.otel[count.index].endpoint
  headers                 = var.otel[count.index].headers
  oauth                   = var.otel[count.index].oauth
}
