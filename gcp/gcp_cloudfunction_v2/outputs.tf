output "name" {
  value = google_cloudfunctions2_function.function.name
}

output "id" {
  value = google_cloudfunctions2_function.function.id
}

output "https_trigger_url" {
  value = google_cloudfunctions2_function.function.service_config[0].uri
}
