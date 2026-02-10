output "id" {
  description = "The resource ID with format projects/{project}/locations/{location}/lakes/{name}"
  value       = google_dataplex_lake.lake.id
}

output "asset_status" {
  description = "Aggregated status of the underlying assets of the lake"
  value       = google_dataplex_lake.lake.asset_status
}

output "create_time" {
  description = "Timestamp when the lake was created"
  value       = google_dataplex_lake.lake.create_time
}

output "effective_labels" {
  description = "All labels present on the resource including those from other clients and services"
  value       = google_dataplex_lake.lake.effective_labels
}

output "metastore_status" {
  description = "Metastore status of the lake"
  value       = google_dataplex_lake.lake.metastore_status
}

output "service_account" {
  description = "Service account associated with this lake"
  value       = google_dataplex_lake.lake.service_account
}

output "state" {
  description = "Current state of the lake (e.g. ACTIVE, CREATING)"
  value       = google_dataplex_lake.lake.state
}

output "terraform_labels" {
  description = "Combination of labels configured directly and via the provider"
  value       = google_dataplex_lake.lake.terraform_labels
}

output "uid" {
  description = "System generated globally unique ID for the lake"
  value       = google_dataplex_lake.lake.uid
}

output "update_time" {
  description = "Timestamp when the lake was last updated"
  value       = google_dataplex_lake.lake.update_time
}
