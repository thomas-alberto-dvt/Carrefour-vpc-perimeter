##########################################
# Required environment variables section #
##########################################
variable "project" {
  description = "GCP project name"
  type        = string
}

variable "region" {
  description = "The region in which the resource belongs to."
  type        = string
}

variable "name" {
  description = "Name for the Apigee Organization"
  type        = string
}

variable "network" {
  description = "Compute Engine network used for Service Networking to be peered with Apigee runtime instances."
  type        = string
}

##########################################
# Optional environment variables section #
##########################################
variable "description" {
  description = "Description for Apigee Org."
  type        = string
  default     = ""
}

variable "billing_type" {
  description = "Billing type for Apigee Org."
  type        = string
  default     = "SUBSCRIPTION"
  validation {
    condition     = contains(["SUBSCRIPTION", "EVALUATION", "PAY-AS-YOU-GO"], var.billing_type)
    error_message = "Value must be one of: 'SUBSCRIPTION, EVALUATION, PAY-AS-YOU-GO'"
  }
}

variable "retention" {
  description = "Retention of the organization"
  type        = string
  default     = "DELETION_RETENTION_UNSPECIFIED"
  validation {
    condition     = contains(["DELETION_RETENTION_UNSPECIFIED", "MINIMUM"], var.retention)
    error_message = "Value must be one of: 'DELETION_RETENTION_UNSPECIFIED', 'MINIMUM'"
  }
}

variable "runtime_type" {
  description = "Runtime type of the Apigee organization based on the Apigee subscription purchased"
  type        = string
  default     = "CLOUD"
  validation {
    condition     = contains(["CLOUD", "HYBRID"], var.runtime_type)
    error_message = "Value must be one of: 'CLOUD', 'HYBRID'"
  }
}

variable "disable_vpc_peering" {
  description = "lag that specifies whether the VPC Peering through Private Google Access should be disabled between the consumer network and Apigee."
  type        = bool
  default     = false
}

variable "dns_zones" {
  description = "Map of dns zones to create between the client project and the google service project"
  type        = list(string)
  default     = []
}

variable "range_mask" {
  description = "IP mask. Refer the documentation to check possible values https://cloud.google.com/apigee/docs/reference/apis/apigee/rest/v1/organizations.instances#CidrRange"
  type        = number
  default     = 22
}

variable "range_mask_management" {
  description = "IP mask. Refer the documentation to check possible values https://cloud.google.com/apigee/docs/reference/apis/apigee/rest/v1/organizations.instances#CidrRange"
  type        = number
  default     = 28
}

variable "ip_address" {
  description = "The IP address or beginning of the address range represented by this resource"
  type        = string
  default     = ""
}

variable "ip_address_management" {
  description = "The IP address for the /28 range used by Apigee Management"
  type        = string
  default     = ""
}

variable "instances" {
  description = "List of Apigee instances"
  type = list(object({
    name         = string
    region       = optional(string, "")
    description  = optional(string, "")
    display_name = optional(string, "")
    ip_range     = optional(string, null)
  }))
}

variable "access_logging_config" {
  description = "Access logging configuration enables the access logging feature at the instance"
  type = object({
    enabled = bool
    filter = optional(string, "")
  })
  default = {
    enabled = false
    filter = ""
  }
}
