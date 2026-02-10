terraform {
  required_providers {
    apigee = {
      source  = "scastria/apigee"
      version = "0.1.53"
    }
  }
}

# Company app resources
resource "apigee_company_app" "default" {
  count = var.company_name == "" ? 0 : 1

  company_name = var.company_name
  name         = var.name
  callback_url = var.callback_url
  attributes   = var.attributes
}

resource "apigee_company_app_credential" "default" {
  count = var.company_name == "" ? 0 : 1

  company_name     = apigee_company_app.default[0].company_name
  company_app_name = apigee_company_app.default[0].name

  consumer_key    = var.consumer_key
  consumer_secret = var.consumer_secret

  api_products = var.api_products
  scopes       = var.scopes
  attributes   = var.credential_attributes
}

# Developer app resources
resource "apigee_developer_app" "default" {
  count = var.company_name == "" ? 1 : 0

  developer_email = var.developer_email
  name            = var.name
  callback_url    = var.callback_url
  attributes      = var.attributes
}

resource "apigee_developer_app_credential" "default" {
  count = var.company_name == "" ? 1 : 0

  developer_email    = apigee_developer_app.default[0].developer_email
  developer_app_name = apigee_developer_app.default[0].name

  consumer_key    = var.consumer_key
  consumer_secret = var.consumer_secret

  api_products = var.api_products
  scopes       = var.scopes
  attributes   = var.credential_attributes
}
