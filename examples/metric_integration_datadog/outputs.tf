output "id" {
  description = "MongoDB Atlas project ID."
  value       = module.atlas_project.id
}

output "metric_integration" {
  description = "Metric integration IDs, integration types, provider types, and metric selections."
  value       = module.atlas_project.metric_integration
}
