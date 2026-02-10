output "project_id" {
  value = var.project
}

output "region" {
  value = google_redis_cluster.default.region
}

output "id" {
  value = google_redis_cluster.default.id
}

output "host" {
  value = google_redis_cluster.default.discovery_endpoints[0].address
}

output "port" {
  value = google_redis_cluster.default.discovery_endpoints[0].port
}