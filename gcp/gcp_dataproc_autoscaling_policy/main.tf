resource "google_dataproc_autoscaling_policy" "default" {
  project   = var.project
  location  = var.region
  policy_id = var.policy_id

  dynamic "worker_config" {
    for_each = length(var.worker_config) > 0 ? [true] : []

    content {
      max_instances = try(var.worker_config.max_instances, null)
      min_instances = try(var.worker_config.min_instances, null)
      weight        = try(var.worker_config.weight, null)
    }
  }

  dynamic "secondary_worker_config" {
    for_each = length(var.secondary_worker_config) > 0 ? [true] : []

    content {
      max_instances = try(var.secondary_worker_config.max_instances, null)
      min_instances = try(var.secondary_worker_config.min_instances, null)
      weight        = try(var.secondary_worker_config.weight, null)
    }
  }

  dynamic "basic_algorithm" {
    for_each = length(var.worker_config) + length(var.secondary_worker_config) + length(var.basic_algorithm) > 0 ? [true] : []

    content {
      cooldown_period = try(var.basic_algorithm.cooldown_period, null)

      yarn_config {
        graceful_decommission_timeout  = try(var.basic_algorithm.yarn_config.graceful_decommission_timeout, "0s")
        scale_up_factor                = try(var.basic_algorithm.yarn_config.scale_up_factor, 0.1)
        scale_down_factor              = try(var.basic_algorithm.yarn_config.scale_down_factor, 0.1)
        scale_up_min_worker_fraction   = try(var.basic_algorithm.yarn_config.scale_up_min_worker_fraction, 0.1)
        scale_down_min_worker_fraction = try(var.basic_algorithm.yarn_config.scale_down_min_worker_fraction, 0.1)
      }
    }
  }
}
