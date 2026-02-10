output "id" {
  description = "The resource id of the Dataplex EntryType"
  value       = google_dataplex_entry_type.entry_type.id
}

output "name" {
  description = "The resource name of the Dataplex EntryType."
  value       = google_dataplex_entry_type.entry_type.name
}

output "uid" {
  description = "System-generated globally unique ID for the Dataplex EntryType."
  value       = google_dataplex_entry_type.entry_type.uid
}

output "create_time" {
  description = "Timestamp when the Dataplex EntryType was created."
  value       = google_dataplex_entry_type.entry_type.create_time
}

output "update_time" {
  description = "Timestamp when the Dataplex EntryType was last updated."
  value       = google_dataplex_entry_type.entry_type.update_time
}

output "terraform_labels" {
  description = "The resource labels of the Dataplex EntryType"
  value       = google_dataplex_entry_type.entry_type.terraform_labels
}

output "effective_labels" {
  description = "The resource effective_labels of the Dataplex Dataplex EntryType "
  value       = google_dataplex_entry_type.entry_type.effective_labels
}

