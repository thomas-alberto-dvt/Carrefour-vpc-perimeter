output "id" {
  description = "The resource ID of the Dataplex DataScan"
  value       = google_dataplex_datascan.primary.id
}

output "name" {
  description = "The resource name of the Dataplex DataScan"
  value       = google_dataplex_datascan.primary.name
}

output "uid" {
  description = "System generated globally unique ID for the Dataplex DataScan"
  value       = google_dataplex_datascan.primary.uid
}

output "create_time" {
  description = "Timestamp when the Dataplex DataScan was created"
  value       = google_dataplex_datascan.primary.create_time
}

output "update_time" {
  description = "Timestamp when the Dataplex DataScan was last updated"
  value       = google_dataplex_datascan.primary.update_time
}

output "state" {
  description = "Current state of the Dataplex DataScan"
  value       = google_dataplex_datascan.primary.state
}

output "type" {
  description = "The type of DataScan (PROFILE, QUALITY, or DISCOVERY)"
  value       = google_dataplex_datascan.primary.type
}

output "terraform_labels" {
  description = "The resource labels of the Dataplex DataScan"
  value       = google_dataplex_datascan.primary.terraform_labels
}

output "effective_labels" {
  description = "The effective labels of the Dataplex DataScan"
  value       = google_dataplex_datascan.primary.effective_labels
}

output "location" {
  description = "The region where the Dataplex DataScan was created"
  value       = google_dataplex_datascan.primary.location
}

output "data_scan_id" {
  description = "The ID of the DataScan"
  value       = google_dataplex_datascan.primary.data_scan_id
}

