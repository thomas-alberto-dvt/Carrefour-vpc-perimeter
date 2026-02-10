terraform {
  required_providers {
    apigee = {
      source  = "scastria/apigee"
      version = "0.1.53"
    }
  }
}

# Company section
resource "apigee_company" "default" {
  count = var.company_name == "" ? 0 : 1

  name         = var.company_name
  display_name = var.display_name
  attributes   = var.attributes
}

resource "apigee_company_developer" "default" {
  count = var.company_name == "" ? 0 : 1

  company_name    = apigee_company.default[0].name
  developer_email = var.email
  role_name       = coalesce(var.role_name, "Company Api Developer")
}

# Developer section
resource "apigee_developer" "default" {
  count = var.company_name == "" ? 1 : 0

  email      = var.email
  first_name = var.first_name
  last_name  = var.last_name
  user_name  = var.user_name
  attributes = var.attributes
}
