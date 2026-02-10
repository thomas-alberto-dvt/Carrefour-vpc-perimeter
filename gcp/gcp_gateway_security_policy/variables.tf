##########################################
# Required environment variables section #
##########################################
variable "project" {
  description = "GCP project name"
  type        = string
}

variable "name" {
  description = "Name of the gateway security policy"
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
  description = "A text description of the gateway policy"
  type        = string
  default     = ""
}

variable "tls_inspection_policy" {
  description = "Name of the TLS Policy resource"
  type        = string
  default     = ""
}
