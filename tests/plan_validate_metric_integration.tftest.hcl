mock_provider "mongodbatlas" {}

variables {
  name   = "test-project"
  org_id = "000000000000000000000000"
}

run "metric_integration_null_no_submodule" {
  command = plan
  assert {
    condition     = length(module.metric_integration) == 0
    error_message = "Expected metric_integration submodule to be disabled when null"
  }
  assert {
    condition     = length(output.metric_integration) == 0
    error_message = "Expected empty metric_integration output when null"
  }
}

run "metric_integration_all_null_lists_no_submodule" {
  command = plan
  variables {
    metric_integration = {}
  }
  assert {
    condition     = length(module.metric_integration) == 0
    error_message = "Expected metric_integration submodule to be disabled when all lists are null"
  }
}

run "metric_integration_all_empty_lists_no_submodule" {
  command = plan
  variables {
    metric_integration = { custom = [], datadog = [], dynatrace = [], new_relic = [] }
  }
  assert {
    condition     = length(module.metric_integration) == 0
    error_message = "Expected metric_integration submodule to be disabled when all lists are empty"
  }
}

run "metric_integration_custom_headers" {
  command = plan
  variables {
    metric_integration = {
      custom = [
        {
          metric_selection        = ["MONGODB_METRICS", "HARDWARE_METRICS"]
          aggregation_temporality = "CUMULATIVE"
          endpoint                = "https://otel.example.com/v1/metrics"
          headers                 = [{ name = "Authorization", value = "Bearer token" }]
        }
      ]
    }
  }
  assert {
    condition     = length(module.metric_integration) == 1
    error_message = "Expected metric_integration submodule to be instantiated"
  }
  assert {
    condition     = module.metric_integration[0].metric_integration[0].provider_type == "CUSTOM"
    error_message = "Expected CUSTOM provider type"
  }
  assert {
    condition     = output.metric_integration[0].metric_selection == toset(["MONGODB_METRICS", "HARDWARE_METRICS"])
    error_message = "Expected metric_selection in the output"
  }
}

run "metric_integration_custom_oauth" {
  command = plan
  variables {
    metric_integration = {
      custom = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otel.example.com/v1/metrics"
          oauth = {
            client_auth_method = "CLIENT_SECRET"
            client_id          = "test-client-id"
            client_secret      = "test-client-secret"
            token_endpoint     = "https://idp.example.com/oauth2/token"
            scopes             = ["metrics.write"]
          }
        }
      ]
    }
  }
  assert {
    condition     = length(module.metric_integration) == 1
    error_message = "Expected metric_integration submodule to be instantiated"
  }
  assert {
    condition     = module.metric_integration[0].metric_integration[0].provider_type == "CUSTOM"
    error_message = "Expected CUSTOM provider type"
  }
}

run "metric_integration_datadog" {
  command = plan
  variables {
    metric_integration = {
      datadog = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otlp.datadoghq.com/v1/metrics"
          headers                 = [{ name = "dd-api-key", value = "test-api-key" }]
        }
      ]
    }
  }
  assert {
    condition     = length(module.metric_integration) == 1
    error_message = "Expected metric_integration submodule to be instantiated"
  }
  assert {
    condition     = module.metric_integration[0].metric_integration[0].provider_type == "DATADOG"
    error_message = "Expected DATADOG provider type"
  }
}

run "metric_integration_dynatrace" {
  command = plan
  variables {
    metric_integration = {
      dynatrace = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://abc12345.live.dynatrace.com/api/v2/otlp/v1/metrics"
          headers                 = [{ name = "Authorization", value = "Api-Token test-token" }]
        }
      ]
    }
  }
  assert {
    condition     = length(module.metric_integration) == 1
    error_message = "Expected metric_integration submodule to be instantiated"
  }
  assert {
    condition     = module.metric_integration[0].metric_integration[0].provider_type == "DYNATRACE"
    error_message = "Expected DYNATRACE provider type"
  }
}

run "metric_integration_new_relic" {
  command = plan
  variables {
    metric_integration = {
      new_relic = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "CUMULATIVE"
          endpoint                = "https://otlp.nr-data.net/v1/metrics"
          headers                 = [{ name = "api-key", value = "test-license-key" }]
        }
      ]
    }
  }
  assert {
    condition     = length(module.metric_integration) == 1
    error_message = "Expected metric_integration submodule to be instantiated"
  }
  assert {
    condition     = module.metric_integration[0].metric_integration[0].provider_type == "NEW_RELIC"
    error_message = "Expected NEW_RELIC provider type"
  }
}

run "metric_integration_multiple_entries" {
  command = plan
  variables {
    metric_integration = {
      custom = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "CUMULATIVE"
          endpoint                = "https://otel1.example.com/v1/metrics"
          headers                 = [{ name = "Authorization", value = "Bearer token1" }]
        },
        {
          metric_selection        = ["HARDWARE_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otel2.example.com/v1/metrics"
          oauth = {
            client_auth_method = "PRIVATE_KEY_JWT"
            client_id          = "test-client-id"
            token_endpoint     = "https://idp.example.com/oauth2/token"
          }
        }
      ]
      datadog = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otlp.datadoghq.com/v1/metrics"
          headers                 = [{ name = "dd-api-key", value = "test-api-key" }]
        }
      ]
    }
  }
  assert {
    condition     = length(module.metric_integration[0].metric_integration) == 3
    error_message = "Expected three metric integration resources"
  }
  assert {
    condition     = [for m in output.metric_integration : m.provider_type] == ["CUSTOM", "CUSTOM", "DATADOG"]
    error_message = "Expected custom entries first, then datadog, in the output"
  }
}

run "metric_integration_sensitive_secrets" {
  command = plan
  variables {
    metric_integration = {
      custom = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "CUMULATIVE"
          endpoint                = "https://otel1.example.com/v1/metrics"
          headers                 = [{ name = "Authorization", value = sensitive("Bearer token") }]
        },
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otel2.example.com/v1/metrics"
          oauth = {
            client_auth_method = "CLIENT_SECRET"
            client_id          = "test-client-id"
            client_secret      = sensitive("test-client-secret")
            token_endpoint     = "https://idp.example.com/oauth2/token"
          }
        }
      ]
    }
  }
  assert {
    condition     = length(module.metric_integration[0].metric_integration) == 2
    error_message = "Expected sensitive header values and client secrets to plan"
  }
  assert {
    condition     = !issensitive(output.metric_integration)
    error_message = "Expected the metric_integration output to stay non-sensitive when secrets are sensitive"
  }
}

run "submodule_sensitive_secrets_keep_plan_readable" {
  command = plan
  module {
    source = "./modules/metric_integration"
  }
  variables {
    project_id = "000000000000000000000000"
    custom = [
      {
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "CUMULATIVE"
        endpoint                = "https://otel1.example.com/v1/metrics"
        headers                 = [{ name = "Authorization", value = sensitive("Bearer token") }]
      },
      {
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "DELTA"
        endpoint                = "https://otel2.example.com/v1/metrics"
        oauth = {
          client_auth_method = "CLIENT_SECRET"
          client_id          = "test-client-id"
          client_secret      = sensitive("test-client-secret")
          token_endpoint     = "https://idp.example.com/oauth2/token"
        }
      }
    ]
  }
  assert {
    condition     = mongodbatlas_metric_integration.custom[0].auth_type == "HEADER" && mongodbatlas_metric_integration.custom[1].auth_type == "OAUTH2"
    error_message = "Expected auth type to follow the entry when secrets are sensitive"
  }
  assert {
    condition = alltrue([
      for r in mongodbatlas_metric_integration.custom :
      !issensitive(r.auth_type) && !issensitive(r.endpoint) && !issensitive(r.metric_selection)
    ])
    error_message = "Expected only the secrets to be sensitive, not the other attributes"
  }
}

run "submodule_custom_headers_uses_header_auth" {
  command = plan
  module {
    source = "./modules/metric_integration"
  }
  variables {
    project_id = "000000000000000000000000"
    custom = [
      {
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "CUMULATIVE"
        endpoint                = "https://otel.example.com/v1/metrics"
        headers                 = [{ name = "Authorization", value = "Bearer token" }]
      }
    ]
  }
  assert {
    condition     = mongodbatlas_metric_integration.custom[0].auth_type == "HEADER"
    error_message = "Expected HEADER auth type when headers are set"
  }
  assert {
    condition     = mongodbatlas_metric_integration.custom[0].integration_type == "OTEL"
    error_message = "Expected OTEL integration type"
  }
  assert {
    condition     = mongodbatlas_metric_integration.custom[0].oauth == null
    error_message = "Expected no oauth configuration when headers are set"
  }
}

run "submodule_custom_oauth_uses_oauth2_auth" {
  command = plan
  module {
    source = "./modules/metric_integration"
  }
  variables {
    project_id = "000000000000000000000000"
    custom = [
      {
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "DELTA"
        endpoint                = "https://otel.example.com/v1/metrics"
        oauth = {
          client_auth_method = "PRIVATE_KEY_JWT"
          client_id          = "test-client-id"
          token_endpoint     = "https://idp.example.com/oauth2/token"
        }
      }
    ]
  }
  assert {
    condition     = mongodbatlas_metric_integration.custom[0].auth_type == "OAUTH2"
    error_message = "Expected OAUTH2 auth type when oauth is set"
  }
  assert {
    condition     = mongodbatlas_metric_integration.custom[0].headers == null
    error_message = "Expected no headers when oauth is set"
  }
  assert {
    condition     = mongodbatlas_metric_integration.custom[0].oauth.client_auth_method == "PRIVATE_KEY_JWT"
    error_message = "Expected oauth configuration to be passed through"
  }
}

run "submodule_named_providers_use_header_auth" {
  command = plan
  module {
    source = "./modules/metric_integration"
  }
  variables {
    project_id = "000000000000000000000000"
    datadog = [
      {
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "DELTA"
        endpoint                = "https://otlp.datadoghq.com/v1/metrics"
        headers                 = [{ name = "dd-api-key", value = "test-api-key" }]
      }
    ]
    dynatrace = [
      {
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "DELTA"
        endpoint                = "https://abc12345.live.dynatrace.com/api/v2/otlp/v1/metrics"
        headers                 = [{ name = "Authorization", value = "Api-Token test-token" }]
      }
    ]
    new_relic = [
      {
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "CUMULATIVE"
        endpoint                = "https://otlp.nr-data.net/v1/metrics"
        headers                 = [{ name = "api-key", value = "test-license-key" }]
      }
    ]
  }
  assert {
    condition = alltrue([
      mongodbatlas_metric_integration.datadog[0].auth_type == "HEADER",
      mongodbatlas_metric_integration.dynatrace[0].auth_type == "HEADER",
      mongodbatlas_metric_integration.new_relic[0].auth_type == "HEADER",
    ])
    error_message = "Expected HEADER auth type for datadog, dynatrace, and new_relic"
  }
}

run "metric_integration_rejects_three_custom_entries" {
  command = plan
  variables {
    metric_integration = {
      custom = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otel1.example.com/v1/metrics"
          headers                 = [{ name = "Authorization", value = "Bearer token1" }]
        },
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otel2.example.com/v1/metrics"
          headers                 = [{ name = "Authorization", value = "Bearer token2" }]
        },
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otel3.example.com/v1/metrics"
          headers                 = [{ name = "Authorization", value = "Bearer token3" }]
        }
      ]
    }
  }
  expect_failures = [var.metric_integration]
}

run "metric_integration_rejects_two_datadog_entries" {
  command = plan
  variables {
    metric_integration = {
      datadog = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otlp.datadoghq.com/v1/metrics"
          headers                 = [{ name = "dd-api-key", value = "test-api-key1" }]
        },
        {
          metric_selection        = ["HARDWARE_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otlp.datadoghq.eu/v1/metrics"
          headers                 = [{ name = "dd-api-key", value = "test-api-key2" }]
        }
      ]
    }
  }
  expect_failures = [var.metric_integration]
}

run "metric_integration_rejects_custom_headers_and_oauth" {
  command = plan
  variables {
    metric_integration = {
      custom = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otel.example.com/v1/metrics"
          headers                 = [{ name = "Authorization", value = "Bearer token" }]
          oauth = {
            client_auth_method = "PRIVATE_KEY_JWT"
            client_id          = "test-client-id"
            token_endpoint     = "https://idp.example.com/oauth2/token"
          }
        }
      ]
    }
  }
  expect_failures = [var.metric_integration]
}

run "metric_integration_rejects_custom_without_auth" {
  command = plan
  variables {
    metric_integration = {
      custom = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otel.example.com/v1/metrics"
        }
      ]
    }
  }
  expect_failures = [var.metric_integration]
}

run "metric_integration_rejects_custom_empty_headers" {
  command = plan
  variables {
    metric_integration = {
      custom = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otel.example.com/v1/metrics"
          headers                 = []
        }
      ]
    }
  }
  expect_failures = [var.metric_integration]
}

run "metric_integration_rejects_datadog_cumulative" {
  command = plan
  variables {
    metric_integration = {
      datadog = [
        {
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "CUMULATIVE"
          endpoint                = "https://otlp.datadoghq.com/v1/metrics"
          headers                 = [{ name = "dd-api-key", value = "test-api-key" }]
        }
      ]
    }
  }
  expect_failures = [var.metric_integration]
}
