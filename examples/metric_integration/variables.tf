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

variable "otel_endpoint" {
  type        = string
  description = "OTLP metrics endpoint URL that authenticates with a header (e.g. https://otel-collector.example.com/v1/metrics)."
}

variable "otel_auth_header" {
  type        = string
  description = "Authorization header value for the OTLP metrics endpoint."
  sensitive   = true
}

variable "otel_oauth_endpoint" {
  type        = string
  description = "OTLP metrics endpoint URL that authenticates with OAuth 2.0 (e.g. https://otel-gateway.example.com/v1/metrics)."
}

variable "oauth_token_endpoint" {
  type        = string
  description = "OAuth 2.0 token endpoint URL (e.g. https://idp.example.com/oauth2/token)."
}

variable "oauth_client_id" {
  type        = string
  description = "OAuth 2.0 client ID registered with the token endpoint."
}

variable "oauth_client_secret" {
  type        = string
  description = "OAuth 2.0 client secret."
  sensitive   = true
}
