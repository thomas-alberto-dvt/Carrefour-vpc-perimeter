output "id" {
  description = "Asset resource ID."
  value       = google_dataplex_asset.asset.id
}

output "create_time" {
  description = "Asset creation time."
  value       = google_dataplex_asset.asset.create_time
}

output "discovery_status" {
  description = "Discovery feature status."
  value       = google_dataplex_asset.asset.discovery_status
}

output "effective_labels" {
  description = "All labels present after creation."
  value       = google_dataplex_asset.asset.effective_labels
}

output "resource_status" {
  description = "Status of the resource referenced by this asset."
  value       = google_dataplex_asset.asset.resource_status
}

output "security_status" {
  description = "Security policy status applied to the asset."
  value       = google_dataplex_asset.asset.security_status
}

output "state" {
  description = "State of the Dataplex asset."
  value       = google_dataplex_asset.asset.state
}

output "terraform_labels" {
  description = "Labels configured in Terraform or provider."
  value       = google_dataplex_asset.asset.terraform_labels
}

output "uid" {
  description = "Globally unique ID for the asset."
  value       = google_dataplex_asset.asset.uid
}

output "update_time" {
  description = "The time when the asset was last updated."
  value       = google_dataplex_asset.asset.update_time
}
