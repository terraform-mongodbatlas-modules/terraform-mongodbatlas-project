output "metric_integration" {
  description = "Metric integration IDs, provider types, and metric selections. `jwks_uri` is set only for integrations that use OAuth with the PRIVATE_KEY_JWT client authentication method."
  value = [
    for r in concat(
      mongodbatlas_metric_integration.custom,
      mongodbatlas_metric_integration.datadog,
      mongodbatlas_metric_integration.dynatrace,
      mongodbatlas_metric_integration.new_relic,
      ) : {
      id               = r.metric_integration_id
      provider_type    = r.provider_type
      metric_selection = r.metric_selection
      jwks_uri         = try(r.oauth.signing_key_info.jwks_uri, null)
    }
  ]
}
