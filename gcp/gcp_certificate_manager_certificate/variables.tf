##########################################
# Required environment variables section #
##########################################

variable "project" {
  description = "GCP project name"
  type        = string
}

#######################################
# Required resource variables section #
#######################################
variable "name" {
  description = "A user-defined name of the certificate"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "region" {
  description = "GCP location for the certificate"
  type        = string
  default     = "global"
}

variable "certificate_id" {
  description = "Name or ID of a existing certificate manager certificate to include in a certificate map"
  type        = string
  default     = ""
}

variable "description" {
  description = "A human-readable description of the resource"
  type        = string
  default     = ""
}

variable "labels" {
  description = "Set of label tags associated with the Certificate resource"
  type        = map(any)
  default     = {}
}

variable "scope" {
  description = "The scope of the certificate"
  type        = string
  default     = "DEFAULT"
}

variable "map_entry" {
  description = "Set to true if you need to create a map entry for this certificate"
  type        = bool
  default     = false
}

variable "map_name" {
  description = "A map entry that is inputted into the cetrificate map"
  type        = string
  default     = ""
}

variable "pem_certificate" {
  description = "The certificate chain in PEM-encoded form"
  type        = string
  default     = ""
}

variable "pem_private_key" {
  description = "The private key of the leaf certificate in PEM-encoded form"
  type        = string
  default     = ""
}

variable "domains" {
  description = "The domains for which a managed SSL certificate will be generated"
  type        = list(any)
  default     = []
}

variable "matcher" {
  description = "A predefined matcher for particular cases, other than SNI selection"
  type        = string
  default     = ""
}
