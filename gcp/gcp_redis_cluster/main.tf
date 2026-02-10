locals {
  shard_count   = var.shard_count > 3 ? var.shard_count : 3
  network       = "projects/${var.project}/global/networks/${var.network}"
  replica_count = var.replica_count < 3 ? var.replica_count : 2
}

resource "google_redis_cluster" "default" {
  project = var.project
  region  = var.region

  name        = var.name
  shard_count = local.shard_count
  psc_configs {
    network = local.network
  }

  authorization_mode          = var.authorization_mode
  transit_encryption_mode     = var.transit_encryption_mode
  replica_count               = local.replica_count
  deletion_protection_enabled = var.deletion_protection_enabled
}
