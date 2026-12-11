variable "project_name" {
  type        = string
  description = "Name of the MongoDB Atlas project."
}

variable "org_id" {
  type        = string
  description = "ID of the MongoDB Atlas organization."
}

variable "datadog_endpoint" {
  type        = string
  description = "Datadog OTLP metrics endpoint URL for your Datadog site."
  default     = "https://otlp.datadoghq.com/v1/metrics"
}

variable "datadog_api_key" {
  type        = string
  description = "Datadog API key."
  sensitive   = true
}
