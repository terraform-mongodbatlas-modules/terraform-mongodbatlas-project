variable "project_id" {
  type        = string
  description = "The MongoDB Atlas project ID."
}

variable "otel" {
  description = "List of OpenTelemetry (OTLP) metric integration configurations. Each entry creates a mongodbatlas_metric_integration resource with integration type OTEL. Set either headers or oauth on each entry."
  type = list(object({
    metric_selection        = set(string)
    aggregation_temporality = string
    endpoint                = string
    provider_type           = optional(string, "CUSTOM")
    headers                 = optional(list(object({ name = string, value = string })))
    oauth = optional(object({
      client_auth_method   = string
      client_id            = string
      token_endpoint       = string
      client_secret        = optional(string)
      scopes               = optional(set(string))
      token_request_params = optional(map(string))
    }))
  }))
  nullable = false
  default  = []
}
