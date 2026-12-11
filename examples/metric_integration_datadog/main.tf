module "atlas_project" {
  source = "../.."

  name   = var.project_name
  org_id = var.org_id

  metric_integration = {
    otel = [
      {
        provider_type           = "DATADOG"
        metric_selection        = ["MONGODB_METRICS", "HARDWARE_METRICS"]
        aggregation_temporality = "DELTA"
        endpoint                = var.datadog_endpoint
        headers                 = [{ name = "dd-api-key", value = var.datadog_api_key }]
      },
    ]
  }
}
