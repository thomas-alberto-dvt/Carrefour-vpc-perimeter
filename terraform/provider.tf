terraform {
  required_version = ">= 1.3"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.50"
    }
  }
}

provider "google" {
  project               = "thomas-alberto-sandbox1"
  billing_project       = "thomas-alberto-sandbox1"
  user_project_override = true
}
