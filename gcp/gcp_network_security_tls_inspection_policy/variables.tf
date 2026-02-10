variable "project" {
  description = "GCP project name"
  type        = string
}

variable "region" {
  description = "The resources location."
  type        = string
}

variable "tls_inspection_policy_name" {
  description = "TLS Policy Name"
  type        = string
}

variable "ca_pool_name" {
  description = "Name of the CA pool associated with the TLS inspection policy"
  type        = string
}

variable "ca_authority_name" {
  description = "Name of the CA Manager"
  type        = string
}

# Optional variables
variable "ca_common_name" {
  description = "Common Name (CN) for the CA Subjet"
  type        = string
  default     = ""
}

variable "ca_organization_name" {
  description = "Organization (O) for the CA Subject"
  type        = string
  default     = ""
}
