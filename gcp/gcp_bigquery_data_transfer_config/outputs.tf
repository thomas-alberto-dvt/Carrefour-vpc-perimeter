output "id" {
  description = "The resource id of the BigQuery Data Transfer Config"
  value       = google_bigquery_data_transfer_config.transfer.id
}

output "name" {
  description = "The resource name of the BigQuery Data Transfer Config"
  value       = google_bigquery_data_transfer_config.transfer.name
}

output "schedule" {
  description = "The schedule of the data transfer"
  value       = google_bigquery_data_transfer_config.transfer.schedule
}

output "destination_dataset_id" {
  description = "Destination dataset id of the transfer config"
  value       = google_bigquery_data_transfer_config.transfer.destination_dataset_id
}

#output "received_location" {
#  value = var.location
#}