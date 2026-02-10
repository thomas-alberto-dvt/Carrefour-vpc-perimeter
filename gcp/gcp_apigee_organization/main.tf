# KMS resources COULD NOT be deleted, please be sure to use a proper name 
# and location before deploying it.
resource "google_kms_key_ring" "apigee_keyring" {
  name     = "${var.name}-keyring"
  project  = var.project
  location = var.region
}

resource "google_kms_crypto_key" "apigee_key" {
  name     = "${var.name}-key"
  key_ring = google_kms_key_ring.apigee_keyring.id

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_project_service_identity" "apigee_sa" {
  provider = google-beta
  project  = var.project
  service  = google_project_service.apigee.service
}

resource "google_kms_crypto_key_iam_member" "apigee_sa_keyuser" {
  crypto_key_id = google_kms_crypto_key.apigee_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"

  member = google_project_service_identity.apigee_sa.member
}

resource "google_project_service" "apigee" {
  project = var.project
  service = "apigee.googleapis.com"
}

resource "google_compute_global_address" "apigee_range" {
  name          = "${var.name}-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = var.range_mask
  address       = var.ip_address
  network       = var.network
}

resource "google_compute_global_address" "apigee_management_range" {
  name          = "${var.name}-management-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = var.range_mask_management
  address       = var.ip_address_management
  network       = var.network
}

resource "google_service_networking_connection" "apigee_vpc_connection" {
  network = var.network
  service = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [
    google_compute_global_address.apigee_range.name,
    google_compute_global_address.apigee_management_range.name
  ]
}

resource "google_service_networking_peered_dns_domain" "dns_peering" {
  for_each = { for dns in toset(var.dns_zones) : "${dns}" => "${dns}" }

  project    = var.project
  name       = replace(each.key, ".", "-")
  network    = var.network
  dns_suffix = replace("${each.key}.", "..", ".")
  service    = google_service_networking_connection.apigee_vpc_connection.service

  depends_on = [
    google_service_networking_connection.apigee_vpc_connection
  ]
}

resource "google_apigee_organization" "apigee_org" {
  analytics_region                     = var.region
  display_name                         = var.name
  description                          = var.description
  project_id                           = var.project
  billing_type                         = var.billing_type
  retention                            = var.retention # Default 7 days
  runtime_type                         = var.runtime_type
  authorized_network                   = var.network
  disable_vpc_peering                  = var.disable_vpc_peering
  runtime_database_encryption_key_name = google_kms_crypto_key.apigee_key.id

  depends_on = [
    google_service_networking_connection.apigee_vpc_connection,
    google_kms_crypto_key_iam_member.apigee_sa_keyuser,
  ]
}

resource "google_apigee_instance" "apigee_instance" {
  for_each = { for instance in var.instances : instance.name => instance }

  name                     = each.value.name
  location                 = each.value.region != "" ? each.value.region : var.region
  description              = each.value.description
  display_name             = each.value.display_name
  ip_range                 = each.value.ip_range
  org_id                   = google_apigee_organization.apigee_org.id
  disk_encryption_key_name = google_kms_crypto_key.apigee_key.id

  dynamic "access_logging_config" {
    for_each = length(var.access_logging_config) !=0 ? [true] : []
    
    content {
      enabled = var.access_logging_config.enabled
      filter  = try(var.access_logging_config.filter, "")
    }
  }
}
