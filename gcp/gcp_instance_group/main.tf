locals {
  instances = [
    for instance in var.instances : (length(regexall("^projects/${var.project}/zones/${var.zone}/instances/.{1,}$", instance)) > 0
      ? instance
      : "projects/${var.project}/zones/${var.zone}/instances/${instance}"
    )
  ]
}

resource "google_compute_instance_group" "default" {
  project = var.project
  name    = var.name
  zone    = var.zone

  network     = var.network
  description = var.description

  instances = local.instances

  dynamic "named_port" {
    for_each = try(var.named_ports, {})
    content {
      name = named_port.key
      port = named_port.value.port
    }
  }
}
