output "project_id" {
  value = var.project
}

output "region" {
  value = google_redis_instance.default.region
}

output "id" {
  value = google_redis_instance.default.id
}

output "name" {
  value = google_redis_instance.default.name
}
output "host" {
  value = google_redis_instance.default.host
}

output "port" {
  value = google_redis_instance.default.port
}
output "cert" {
  value = var.transit_encryption_mode == "SERVER_AUTHENTICATION" ? google_redis_instance.default.server_ca_certs[0].cert : ""
}
output "nodes" {
  value = google_redis_instance.default.nodes
}

output "current_location_id" {
  value = google_redis_instance.default.current_location_id
}
