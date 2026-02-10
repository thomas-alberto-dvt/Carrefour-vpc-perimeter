##########################################
# Required environment variables section #
##########################################
variable "project" {
  description = "GCP project name"
  type        = string
}

variable "name" {
  description = "Name of the URL list policy"
  type        = string
}

variable "region" {
  description = "The GCS region"
  type        = string
  default     = "europe-west1"
}

#######################################
# Optional resource variables section #
#######################################
variable "description" {
  description = "A text description of the URL list"
  type        = string
  default     = ""
}

variable "values" {
  description = "FQDNs and URLs values"
  type        = list(string)
  default     = [""]
}
