variable "project_id" {
  type        = string
  description = "The MongoDB Atlas project ID."
}

variable "custom" {
  description = "List of custom OTLP endpoint metric integration configurations. Each entry creates a mongodbatlas_metric_integration resource with provider type CUSTOM. Set either headers or oauth on each entry."
  type = list(object({
    metric_selection        = set(string)
    aggregation_temporality = string
    endpoint                = string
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

variable "datadog" {
  description = "List of Datadog metric integration configurations. Each entry creates a mongodbatlas_metric_integration resource with provider type DATADOG."
  type = list(object({
    metric_selection        = set(string)
    aggregation_temporality = string
    endpoint                = string
    headers                 = list(object({ name = string, value = string }))
  }))
  nullable = false
  default  = []
}

variable "dynatrace" {
  description = "List of Dynatrace metric integration configurations. Each entry creates a mongodbatlas_metric_integration resource with provider type DYNATRACE."
  type = list(object({
    metric_selection        = set(string)
    aggregation_temporality = string
    endpoint                = string
    headers                 = list(object({ name = string, value = string }))
  }))
  nullable = false
  default  = []
}

variable "new_relic" {
  description = "List of New Relic metric integration configurations. Each entry creates a mongodbatlas_metric_integration resource with provider type NEW_RELIC."
  type = list(object({
    metric_selection        = set(string)
    aggregation_temporality = string
    endpoint                = string
    headers                 = list(object({ name = string, value = string }))
  }))
  nullable = false
  default  = []
}
