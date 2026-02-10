resource "google_apigee_environment" "default" {
  org_id = var.org_id
  name   = var.name

  description       = var.description
  display_name      = var.display_name
  api_proxy_type    = var.api_proxy_type
  deployment_type   = var.deployment_type
  type              = var.type
  forward_proxy_uri = var.forward_proxy_uri

  dynamic "node_config" {
    for_each = length(var.node_config) > 0 ? [true] : []

    content {
      min_node_count               = try(var.node_config.min_node_count, null)
      max_node_count               = try(var.node_config.max_node_count, null)
      current_aggregate_node_count = try(var.node_config.current_aggregate_node_count, null)
    }
  }

  # dynamic "properties" {
  #   for_each = length(var.properties) > 0 ? [true] : []
  # 
  #   content {
  #     dynamic "property" {
  #       for_each = var.properties
  # 
  #       content {
  #         name  = property.key
  #         value = property.value
  #       }
  #     }
  #   }
  # }
}

# resource "google_apigee_environment_addons_config" "default" {
#   env_id            = google_apigee_environment.default.id
#   analytics_enabled = var.analytics_enabled
# }

resource "google_apigee_instance_attachment" "default" {
  count = var.instance_id != "" ? 1 : 0

  instance_id = var.instance_id
  environment = google_apigee_environment.default.name
}
