output "id" {
  value = google_cloud_run_service.default.id
}

output "name" {
  value = google_cloud_run_service.default.name
}

output "status" {
  value = google_cloud_run_service.default.status[0]
}

output "url" {
  value = google_cloud_run_service.default.status[0].url
}
