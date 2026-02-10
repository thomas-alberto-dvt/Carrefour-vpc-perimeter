terraform {
  required_version = ">= 1.3"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0, < 7.0"
    }
  }
}

provider "google" {
  project               = "thomas-alberto-sandbox1"
  billing_project       = "thomas-alberto-sandbox1"
  user_project_override = true
}
