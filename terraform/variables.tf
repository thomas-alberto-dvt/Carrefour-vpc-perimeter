##########################################
# Required environment variables section #
##########################################

variable "access_policy_id" {
  description = "Numeric ID of the Access Context Manager policy (without 'accessPolicies/' prefix)"
  type        = string
}

#######################################
# Required resource variables section #
#######################################

variable "perimeter_name" {
  description = "Short name of the service perimeter, used as title and in the resource name"
  type        = string
}

###########################################
# Optional perimeter variables section    #
###########################################

variable "description" {
  description = "Description of the service perimeter"
  type        = string
  default     = ""
}

variable "perimeter_type" {
  description = "Type of the service perimeter. Valid values are PERIMETER_TYPE_REGULAR or PERIMETER_TYPE_BRIDGE"
  type        = string
  default     = "PERIMETER_TYPE_REGULAR"
}

variable "use_explicit_dry_run_spec" {
  description = "If true, the configuration is placed in the spec (dry-run) block instead of status (enforced)"
  type        = bool
  default     = false
}

variable "project_numbers" {
  description = "List of GCP project numbers to include inside the perimeter. Format: ['123456789']"
  type        = list(string)
  default     = []
}

variable "restricted_services" {
  description = "List of GCP services to restrict inside the perimeter. Example: ['storage.googleapis.com']"
  type        = list(string)
  default     = []
}

variable "enable_vpc_accessible_services" {
  description = "If true, restricts which services are accessible from within the perimeter VPC networks"
  type        = bool
  default     = false
}

variable "vpc_accessible_services" {
  description = "List of services accessible from VPC networks inside the perimeter when enable_vpc_accessible_services is true"
  type        = list(string)
  default     = []
}

variable "ingress_policies" {
  description = "List of ingress policies for the perimeter"
  type        = list(any)
  default     = []
}

variable "egress_policies" {
  description = "List of egress policies for the perimeter"
  type        = list(any)
  default     = []
}

###########################################
# Optional access level variables section #
###########################################

variable "access_level_description" {
  description = "Description of the access level"
  type        = string
  default     = ""
}

variable "access_level_members" {
  description = "List of members that will have access through the access level. Format: ['user:email@domain.com', 'serviceAccount:sa@project.iam.gserviceaccount.com']"
  type        = list(string)
  default     = []
}

variable "access_level_ip_ranges" {
  description = "List of allowed IP ranges in CIDR format for the access level"
  type        = list(string)
  default     = []
}

variable "access_level_regions" {
  description = "List of allowed regions for the access level. Format: ['ES', 'US']"
  type        = list(string)
  default     = []
}

variable "access_level_combining_function" {
  description = "How the conditions list should be combined to determine if a request is granted. Valid values are AND and OR"
  type        = string
  default     = "AND"
}

variable "access_level_negate" {
  description = "If true, the access level condition is negated (access is granted if the condition is NOT met)"
  type        = bool
  default     = false
}

variable "access_level_required_access_levels" {
  description = "List of other access level resource names that must be granted for this access level to be granted"
  type        = list(string)
  default     = []
}

variable "access_level_device_policy" {
  description = "Device policy configuration for the access level"
  type        = map(any)
  default     = {}
}

variable "access_level_vpc_network_sources" {
  description = "List of VPC network sources for the access level condition"
  type        = list(any)
  default     = []
}

variable "access_level_custom_expression" {
  description = "CEL expression for a custom access level. If set, the basic block is replaced by a custom block"
  type        = string
  default     = ""
}

variable "access_level_custom_title" {
  description = "Title for the custom CEL expression"
  type        = string
  default     = ""
}

variable "access_level_custom_description" {
  description = "Description for the custom CEL expression"
  type        = string
  default     = ""
}

variable "access_level_custom_location" {
  description = "String indicating the location of the custom CEL expression for error reporting"
  type        = string
  default     = ""
}
