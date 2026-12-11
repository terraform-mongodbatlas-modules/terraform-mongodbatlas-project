variable "project_name" {
  type        = string
  description = "Name of the MongoDB Atlas project."
}

variable "org_id" {
  type        = string
  description = "ID of the MongoDB Atlas organization."
}

variable "bcp_authorized_email" {
  type        = string
  description = "Email address of the user authorized to update the Backup Compliance Policy."
}

variable "bcp_authorized_user_first_name" {
  type        = string
  description = "First name of the user authorized to update the Backup Compliance Policy."
}

variable "bcp_authorized_user_last_name" {
  type        = string
  description = "Last name of the user authorized to update the Backup Compliance Policy."
}

variable "otel_endpoint" {
  type        = string
  description = "OTel collector endpoint URL (e.g. https://otel-collector.example.com:4318)."
}

variable "otel_auth_header" {
  type        = string
  description = "Authorization header value for the OTel collector."
  sensitive   = true
}

variable "metric_otel_endpoint" {
  type        = string
  description = "OTLP metrics endpoint URL that authenticates with OAuth 2.0 (e.g. https://otel-gateway.example.com/v1/metrics)."
}

variable "metric_oauth_token_endpoint" {
  type        = string
  description = "OAuth 2.0 token endpoint URL (e.g. https://idp.example.com/oauth2/token)."
}

variable "metric_oauth_client_id" {
  type        = string
  description = "OAuth 2.0 client ID registered with the token endpoint."
}
