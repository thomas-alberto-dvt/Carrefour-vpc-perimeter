terraform {
  required_providers {
    apigee = {
      source  = "scastria/apigee"
      version = "0.1.53"
    }
  }
}

resource "apigee_product" "default" {
  name                  = var.name
  description           = coalesce(var.description, "${title(var.name)} Product")
  display_name          = coalesce(var.display_name, "${title(var.name)} Product")
  auto_approval_type    = var.auto_approval_type
  quota                 = var.quota > 0 ? var.quota : null
  quota_interval        = var.quota_interval > 0 ? var.quota_interval : null
  quota_time_unit       = var.quota_time_unit != "" ? var.quota_time_unit : null
  api_resources         = length(var.proxies) > 0 ? null : (length(var.api_resources) > 0 ? var.api_resources : null)
  environments          = var.environments
  proxies               = length(var.proxies) > 0 ? var.proxies : null
  scopes                = var.scopes
  attributes            = var.attributes
  operation_config_type = length(var.operations) > 0 ? var.operation_config_type : null

  dynamic "operation" {
    for_each = var.operations

    content {
      api_source      = operation.value.api_source
      path            = operation.value.path
      methods         = operation.value.methods
      quota           = operation.value.quota
      quota_interval  = operation.value.quota_interval
      quota_time_unit = operation.value.quota_time_unit
      attributes      = operation.value.attributes
    }
  }
}
