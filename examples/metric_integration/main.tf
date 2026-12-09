module "atlas_project" {
  source = "../.."

  name   = var.project_name
  org_id = var.org_id

  metric_integration = {
    datadog = [
      {
        metric_selection        = ["MONGODB_METRICS", "HARDWARE_METRICS"]
        aggregation_temporality = "DELTA"
        endpoint                = var.datadog_endpoint
        headers                 = [{ name = "dd-api-key", value = var.datadog_api_key }]
      },
    ]
    custom = [
      {
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "CUMULATIVE"
        endpoint                = var.otel_endpoint
        headers                 = [{ name = "Authorization", value = var.otel_auth_header }]
      },
      {
        metric_selection        = ["MONGODB_METRICS", "DB_STATS"]
        aggregation_temporality = "DELTA"
        endpoint                = var.otel_oauth_endpoint
        oauth = {
          client_auth_method = "CLIENT_SECRET"
          client_id          = var.oauth_client_id
          client_secret      = var.oauth_client_secret
          token_endpoint     = var.oauth_token_endpoint
        }
      },
    ]
  }
}
