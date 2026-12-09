output "metric_integration" {
  description = "Metric integration IDs, integration types, provider types, and metric selections. `jwks_uri` is set only for integrations that use OAuth with the PRIVATE_KEY_JWT client authentication method."
  value = [
    for r in mongodbatlas_metric_integration.otel : {
      id               = r.metric_integration_id
      integration_type = r.integration_type
      provider_type    = r.provider_type
      metric_selection = r.metric_selection
      jwks_uri         = try(r.oauth.signing_key_info.jwks_uri, null)
    }
  ]
}
