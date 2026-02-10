#################################
##### Recreable Certificate #####
#################################

resource "random_id" "certificate" {
  count = var.recreable_certificate ? 1 : 0

  byte_length = 4
  prefix      = trimprefix("${var.name}-certificate-", "-")

  keepers = {
    domains = join(",", var.domains)
  }
}

resource "google_compute_managed_ssl_certificate" "default" {
  project = var.project
  name    = var.recreable_certificate ? random_id.certificate.0.hex : trimprefix("${var.name}-certificate", "-")
  type    = "MANAGED"

  managed {
    domains = var.domains
  }

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [
    random_id.certificate
  ]
}
