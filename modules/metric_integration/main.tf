resource "mongodbatlas_metric_integration" "otel" {
  count            = length(var.otel)
  project_id       = var.project_id
  integration_type = "OTEL"
  provider_type    = var.otel[count.index].provider_type
  # The [*] splat instead of a null check or can(): it gives an empty list when oauth is null.
  # A null check gives a sensitive result when oauth holds a sensitive client_secret, and can()
  # gives an unknown result when the client_id is unknown until apply. Either would hide
  # auth_type in the plan.
  auth_type = length(var.otel[count.index].oauth[*]) > 0 ? "OAUTH2" : "HEADER"

  metric_selection        = var.otel[count.index].metric_selection
  aggregation_temporality = var.otel[count.index].aggregation_temporality
  endpoint                = var.otel[count.index].endpoint
  headers                 = var.otel[count.index].headers
  oauth                   = var.otel[count.index].oauth
}
