locals {
  default_name = var.routable == true ? "routable-sva" : "non-routable-sva"
  name         = var.name != "" ? var.name : local.default_name

  instance_sizing = (var.max_instances + var.min_instances > 0
    ? true
    : var.min_throughput + var.max_throughput == 0 ? true : false
  )

  subnet_name = (length(regexall("^projects/.{1,}/regions/.{1,}/subnetworks/.{1,}$", var.subnet_name)) > 0
    ? split("/", var.subnet_name)[5]
    : var.subnet_name
  )
  subnet_project = (length(regexall("^projects/.{1,}/regions/.{1,}/subnetworks/.{1,}$", var.subnet_name)) > 0
    ? split("/", var.subnet_name)[1]
    : ""
  )

  min_throughput = max(200, var.min_throughput)
  max_throughput = max(local.min_throughput, var.max_throughput == 0 ? 1000 : var.max_throughput)
  min_instances  = max(2, var.min_instances)
  max_instances  = min(10, max(local.min_instances, var.max_instances == 0 ? 10 : var.max_instances))
}

resource "google_vpc_access_connector" "svc_connector" {
  # provider = google-beta

  project = var.project
  name    = local.name
  region  = var.region

  ip_cidr_range = var.subnet_name == "" ? var.ip_cidr_range : null
  network       = var.subnet_name == "" ? var.network_name : null

  dynamic "subnet" {
    for_each = var.subnet_name != "" ? [true] : []
    content {
      name       = local.subnet_name
      project_id = coalesce(local.subnet_project, try(var.subnet_project, var.project))
    }
  }

  machine_type   = var.machine_type
  min_throughput = local.instance_sizing ? null : local.min_throughput
  max_throughput = local.instance_sizing ? null : local.max_throughput
  min_instances  = local.instance_sizing ? local.min_instances : null
  max_instances  = local.instance_sizing ? local.max_instances : null

  lifecycle {
    ignore_changes = [
      max_throughput
    ]
  }
}
