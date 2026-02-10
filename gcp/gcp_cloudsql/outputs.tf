output "project_id" {
  value = var.project
}

output "region" {
  value = google_sql_database_instance.default.region
}

output "id" {
  value = google_sql_database_instance.default.id
}

output "psc_link" {
  value = google_sql_database_instance.default.psc_service_attachment_link
}