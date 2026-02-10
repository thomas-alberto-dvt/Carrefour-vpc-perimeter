output "id" {
  value = google_pubsub_topic.default.id
}

output "name" {
  value = google_pubsub_topic.default.name
}

output "schema" {
  value = var.schema_definition != "" ? google_pubsub_schema.default[0].id : ""
}
