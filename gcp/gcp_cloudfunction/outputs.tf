output "name" {
  value = google_cloudfunctions_function.function.name
}

output "id" {
  value = google_cloudfunctions_function.function.id
}

output "https_trigger_url" {
  value = local.trigger_http ? google_cloudfunctions_function.function.https_trigger_url : ""
}
