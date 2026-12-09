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

run "metric_integration_null_list_no_submodule" {
  command = plan
  variables {
    metric_integration = {}
  }
  assert {
    condition     = length(module.metric_integration) == 0
    error_message = "Expected metric_integration submodule to be disabled when the otel list is null"
  }
}

run "metric_integration_empty_list_no_submodule" {
  command = plan
  variables {
    metric_integration = { otel = [] }
  }
  assert {
    condition     = length(module.metric_integration) == 0
    error_message = "Expected metric_integration submodule to be disabled when the otel list is empty"
  }
}

run "metric_integration_otel_headers" {
  command = plan
  variables {
    metric_integration = {
      otel = [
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
    condition     = output.metric_integration[0].integration_type == "OTEL"
    error_message = "Expected OTEL integration type in the output"
  }
  assert {
    condition     = output.metric_integration[0].provider_type == "CUSTOM"
    error_message = "Expected provider type to default to CUSTOM"
  }
  assert {
    condition     = output.metric_integration[0].metric_selection == toset(["MONGODB_METRICS", "HARDWARE_METRICS"])
    error_message = "Expected metric_selection in the output"
  }
}

run "metric_integration_otel_oauth" {
  command = plan
  variables {
    metric_integration = {
      otel = [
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
    condition     = output.metric_integration[0].provider_type == "CUSTOM"
    error_message = "Expected provider type to default to CUSTOM"
  }
}

run "metric_integration_otel_provider_types" {
  command = plan
  variables {
    metric_integration = {
      otel = [
        {
          provider_type           = "DATADOG"
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://otlp.datadoghq.com/v1/metrics"
          headers                 = [{ name = "dd-api-key", value = "test-api-key" }]
        },
        {
          provider_type           = "DYNATRACE"
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "DELTA"
          endpoint                = "https://abc12345.live.dynatrace.com/api/v2/otlp/v1/metrics"
          headers                 = [{ name = "Authorization", value = "Api-Token test-token" }]
        },
        {
          provider_type           = "NEW_RELIC"
          metric_selection        = ["MONGODB_METRICS"]
          aggregation_temporality = "CUMULATIVE"
          endpoint                = "https://otlp.nr-data.net/v1/metrics"
          headers                 = [{ name = "api-key", value = "test-license-key" }]
        },
        {
          metric_selection        = ["HARDWARE_METRICS"]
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
  }
  assert {
    condition     = length(module.metric_integration[0].metric_integration) == 4
    error_message = "Expected four metric integration resources"
  }
  assert {
    condition     = [for m in output.metric_integration : m.provider_type] == ["DATADOG", "DYNATRACE", "NEW_RELIC", "CUSTOM"]
    error_message = "Expected provider types in list order, with CUSTOM as the default"
  }
}

run "metric_integration_sensitive_secrets" {
  command = plan
  variables {
    metric_integration = {
      otel = [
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

run "metric_integration_credentials_unknown_until_apply" {
  command = plan
  module {
    source = "./tests/metric_integration_computed_secret"
  }
  assert {
    condition     = length(output.metric_integration) == 2
    error_message = "Expected both metric integrations to plan when credentials are unknown until apply"
  }
  assert {
    condition     = [for m in output.metric_integration : m.provider_type] == ["CUSTOM", "CUSTOM"]
    error_message = "Expected provider types to be known at plan when credentials are unknown until apply"
  }
}

run "submodule_sensitive_secrets_keep_plan_readable" {
  command = plan
  module {
    source = "./modules/metric_integration"
  }
  variables {
    project_id = "000000000000000000000000"
    otel = [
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
    condition     = mongodbatlas_metric_integration.otel[0].auth_type == "HEADER" && mongodbatlas_metric_integration.otel[1].auth_type == "OAUTH2"
    error_message = "Expected auth type to follow the entry when secrets are sensitive"
  }
  assert {
    condition = alltrue([
      for r in mongodbatlas_metric_integration.otel :
      !issensitive(r.auth_type) && !issensitive(r.provider_type) && !issensitive(r.endpoint) && !issensitive(r.metric_selection)
    ])
    error_message = "Expected only the secrets to be sensitive, not the other attributes"
  }
}

run "submodule_headers_use_header_auth" {
  command = plan
  module {
    source = "./modules/metric_integration"
  }
  variables {
    project_id = "000000000000000000000000"
    otel = [
      {
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "CUMULATIVE"
        endpoint                = "https://otel.example.com/v1/metrics"
        headers                 = [{ name = "Authorization", value = "Bearer token" }]
      }
    ]
  }
  assert {
    condition     = mongodbatlas_metric_integration.otel[0].auth_type == "HEADER"
    error_message = "Expected HEADER auth type when headers are set"
  }
  assert {
    condition     = mongodbatlas_metric_integration.otel[0].integration_type == "OTEL"
    error_message = "Expected OTEL integration type"
  }
  assert {
    condition     = mongodbatlas_metric_integration.otel[0].provider_type == "CUSTOM"
    error_message = "Expected provider type to default to CUSTOM"
  }
  assert {
    condition     = mongodbatlas_metric_integration.otel[0].oauth == null
    error_message = "Expected no oauth configuration when headers are set"
  }
}

run "submodule_oauth_uses_oauth2_auth" {
  command = plan
  module {
    source = "./modules/metric_integration"
  }
  variables {
    project_id = "000000000000000000000000"
    otel = [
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
    condition     = mongodbatlas_metric_integration.otel[0].auth_type == "OAUTH2"
    error_message = "Expected OAUTH2 auth type when oauth is set"
  }
  assert {
    condition     = mongodbatlas_metric_integration.otel[0].headers == null
    error_message = "Expected no headers when oauth is set"
  }
  assert {
    condition     = mongodbatlas_metric_integration.otel[0].oauth.client_auth_method == "PRIVATE_KEY_JWT"
    error_message = "Expected oauth configuration to be passed through"
  }
}

run "submodule_provider_type_is_passed_through" {
  command = plan
  module {
    source = "./modules/metric_integration"
  }
  variables {
    project_id = "000000000000000000000000"
    otel = [
      {
        provider_type           = "DATADOG"
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "DELTA"
        endpoint                = "https://otlp.datadoghq.com/v1/metrics"
        headers                 = [{ name = "dd-api-key", value = "test-api-key" }]
      }
    ]
  }
  assert {
    condition     = mongodbatlas_metric_integration.otel[0].provider_type == "DATADOG"
    error_message = "Expected the provider type of the entry on the resource"
  }
  assert {
    condition     = mongodbatlas_metric_integration.otel[0].auth_type == "HEADER"
    error_message = "Expected HEADER auth type when headers are set"
  }
}

run "metric_integration_rejects_headers_and_oauth" {
  command = plan
  variables {
    metric_integration = {
      otel = [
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

run "metric_integration_rejects_entry_without_auth" {
  command = plan
  variables {
    metric_integration = {
      otel = [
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

run "metric_integration_rejects_empty_headers" {
  command = plan
  variables {
    metric_integration = {
      otel = [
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
