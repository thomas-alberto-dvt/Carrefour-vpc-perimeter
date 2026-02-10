##########################################
# Required environment variables section #
##########################################
variable "project" {
  description = "GCP project name"
  type        = string
}

##############################
# Optional variables section #
##############################

variable "region" {
  description = "GCP Region to deploy the certificate, empty means global"
  type        = string
  default     = ""
}

variable "name" {
  description = "Name of the certificate instance, prior to name_prefix"
  type        = string
  default     = ""
}

variable "name_prefix" {
  description = "Prefix that generates an unique UUID name instance"
  type        = string
  default     = ""
}

variable "description" {
  description = "Human readable description for the certificate"
  type        = string
  default     = ""
}

variable "certificate" {
  description = "The certificate in PEM format"
  type        = string
}

variable "private_key" {
  description = "The write-only private key in PEM format"
  type        = string
}
