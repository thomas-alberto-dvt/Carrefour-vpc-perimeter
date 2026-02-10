variable "name" {
  description = "The name of the policy based route"
  type = string
}

variable "network" {
  description = "FQDN of the attached VPC, e.g.  projects/my-project/global/networks/my-network."
  type = string
}

variable "ip_cidr_range" {
  description = "The IP range that this internal range defines"
  type = string
}

variable "project" {
  description = "Google Cloud project"
  type = string
}

## Optional variables

variable "description" {
  description = "Description"
  type = string
  default = ""
}

variable "usage" {
  description = "The type of usage set for this InternalRange. Possible values: FOR_VPC, EXTERNAL_TO_VPC"
  type = string
  default = "FOR_VPC"
  validation {
    condition = var.usage == "FOR_VPC" || var.usage == "EXTERNAL_TO_VPC"
    error_message = "Values must be 'FOR_VPC' or 'EXTERNAL_TO_VPC', current value is: ${var.usage}"
  }
}

variable "peering" {
  description = "The type of peering set for this internal range. Possible values: FOR_SELF, FOR_PEER, NOT_SHARED"
  type = string
  default = "FOR_SELF"
  validation {
    condition = var.peering == "FOR_SELF" || var.peering == "FOR_PEER" || var.peering == "NOT_SHARED"
    error_message = "Values must be FOR_SELF, FOR_PEER, NOT_SHARED, current value is: ${var.peering}"
  }
}

variable "labels" {
  description = "Labels"
  type = any
  default = {}
}