output "id" {
  value = google_apigee_sharedflow.default[0].id
}

output "revision" {
  value = google_apigee_sharedflow.default[0].revision
}

output "deployment_id" {
  value = length(var.deployments) == 0 ? "" : google_apigee_sharedflow_deployment.default[element(keys(var.deployments), 0)].id
}

output "deployment_revision" {
  value = length(var.deployments) == 0 ? "" : google_apigee_sharedflow_deployment.default[element(keys(var.deployments), 0)].revision
}
