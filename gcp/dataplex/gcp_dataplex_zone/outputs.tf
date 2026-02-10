output "id" {
  description = "ID of the Dataplex zone"
  value       = google_dataplex_zone.zone.id
}

output "asset_status" {
  description = "Aggregated status of underlying assets"
  value       = google_dataplex_zone.zone.asset_status
}

output "create_time" {
  description = "When the zone was created"
  value       = google_dataplex_zone.zone.create_time
}

output "effective_labels" {
  description = "All effective labels (including those from other sources)"
  value       = google_dataplex_zone.zone.effective_labels
}

output "state" {
  description = "Zone state"
  value       = google_dataplex_zone.zone.state
}

output "labels" {
  description = "Terraform-managed and provider labels for the zone"
  value       = google_dataplex_zone.zone.terraform_labels
}

output "uid" {
  description = "Globally unique ID for the zone"
  value       = google_dataplex_zone.zone.uid
}

output "update_time" {
  description = "When the zone was last updated"
  value       = google_dataplex_zone.zone.update_time
}