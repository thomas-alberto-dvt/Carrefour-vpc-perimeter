##########################################
# Required environment variables section #
##########################################
variable "project" {
  description = "GCP project name"
  type        = string
}

variable "name" {
  description = "Name of the rule"
  type        = string
}

variable "region" {
  description = "Region where the rule belongs to"
  type        = string
  default     = "europe-west1"
}

variable "policy_name" {
  description = "The name of the gatewat security policy this rule belongs to"
  type        = string
}

variable "priority" {
  description = "Priority of the rule. Must be unique within the policy"
  type        = number
}

variable "session_matcher" {
  description = "CEL expression for matching on session criteria"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################
variable "description" {
  description = "Rule description"
  type        = string
  default     = ""
}

variable "enabled" {
  description = "Flag to enable or disable the rule"
  type        = bool
  default     = true
}

variable "basic_profile" {
  description = "Profile which tells what the primitive action should be. Possible values are: ALLOW, DENY, BASIC_PROFILE_UNSPECIFIED"
  type        = string
  default     = "ALLOW"
}

variable "application_matcher" {
  description = "CEL expression for matching on L7/application level criteria. If Application Matcher is set and no TLS Policy is configure it will only inspect HTTP requests"
  type        = string
  default     = ""
}

variable "tls_inspection_enabled" {
  description = "Flag to enable TLS inspection of traffic matching on. Can only be true if the parent GatewaySecurityPolicy references a TLSInspectionConfig"
  type        = bool
  default     = false
}
