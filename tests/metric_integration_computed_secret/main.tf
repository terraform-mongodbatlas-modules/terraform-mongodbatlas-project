terraform {
  required_version = ">= 1.10"

  required_providers {
    mongodbatlas = {
      source  = "mongodb/mongodbatlas"
      version = "~> 2.20"
    }
  }
}

# Stands in for a credential that another resource creates in the same configuration, so its value
# is unknown until apply.
resource "terraform_data" "secret" {
  input = "computed-at-apply"
}

module "atlas_project" {
  source = "../.."

  name   = "test-project"
  org_id = "000000000000000000000000"

  metric_integration = {
    otel = [
      {
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "CUMULATIVE"
        endpoint                = "https://otel1.example.com/v1/metrics"
        headers                 = [{ name = "Authorization", value = terraform_data.secret.output }]
      },
      {
        metric_selection        = ["MONGODB_METRICS"]
        aggregation_temporality = "DELTA"
        endpoint                = "https://otel2.example.com/v1/metrics"
        oauth = {
          client_auth_method = "CLIENT_SECRET"
          client_id          = terraform_data.secret.output
          client_secret      = terraform_data.secret.output
          token_endpoint     = "https://idp.example.com/oauth2/token"
        }
      },
    ]
  }
}

output "metric_integration" {
  description = "Metric integrations planned by the module."
  value       = module.atlas_project.metric_integration
}
