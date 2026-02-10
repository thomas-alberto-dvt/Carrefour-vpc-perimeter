output "name" {
  value = google_access_context_manager_service_perimeter.default.name
}

output "title" {
  value = google_access_context_manager_service_perimeter.default.title
}

output "create_time" {
  value = google_access_context_manager_service_perimeter.default.create_time
}

output "update_time" {
  value = google_access_context_manager_service_perimeter.default.update_time
}

output "access_level_name" {
  value = local.create_access_level ? google_access_context_manager_access_level.default[0].name : ""
}
