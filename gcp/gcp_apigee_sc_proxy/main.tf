terraform {
  required_providers {
    apigee = {
      source  = "scastria/apigee"
      version = "0.1.53"
    }
  }
}

resource "apigee_proxy" "default" {
  count = var.bundle != "" ? 1 : 0

  name        = var.name
  bundle      = var.bundle
  bundle_hash = var.bundle_hash
}

resource "apigee_proxy_deployment" "default" {
  for_each = var.deployments

  proxy_name       = var.name
  environment_name = each.key
  revision         = each.value.revision > 0 ? each.value.revision : apigee_proxy.default[0].revision
  delay            = each.value.delay
  service_account  = each.value.service_account

  depends_on = [
    apigee_proxy.default
  ]
}

resource "apigee_proxy_kvm" "default" {
  count = try(var.kvm.name, "") != "" ? 1 : 0

  proxy_name = var.name
  name       = var.kvm.name

  encrypted       = var.kvm.encrypted
  entry           = var.kvm.encrypted ? null : var.kvm.entries
  sensitive_entry = var.kvm.encrypted ? var.kvm.entries : null

  depends_on = [
    apigee_proxy.default
  ]
}

resource "apigee_proxy_policy" "default" {
  for_each = var.policies

  proxy_name = var.name
  name       = var.name
  revision   = each.value.revision > 0 ? each.value.revision : apigee_proxy.default[0].revision
  file       = each.value.file
  file_hash  = filebase64sha256(each.value.file)

  depends_on = [
    apigee_proxy.default
  ]
}
