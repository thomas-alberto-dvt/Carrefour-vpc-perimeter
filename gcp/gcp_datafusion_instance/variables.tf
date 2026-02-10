#######################################
# Required resource variables section #
#######################################

variable "project" {
  description = "GCP project name"
  type        = string
}

variable "region" {
  description = "GCP Region to deploy the cloud run service"
  type        = string
}

variable "name" {
  description = "The ID of the instance or a fully qualified identifier for the instance"
  type        = string
}

variable "type" {
  description = "Represents the type of Data Fusion instance, valid values are BASIC. ENTERPRISE, DEVELOPER"
  type        = string
  default     = "BASIC"
}

##############################
# Optional variables section #
##############################
variable "display_name" {
  description = "Display name for an instance"
  type        = string
  default     = ""
}

variable "description" {
  description = "A description for the instance"
  type        = string
  default     = ""
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the created resources"
  type        = map(any)
  default     = {}
}

variable "enable_stackdriver_logging" {
  description = "Set true to enable Stackdriver logging"
  type        = bool
  default     = false
}

variable "enable_stackdriver_monitoring" {
  description = "Set true to enable Stackdriver Monitoring"
  type        = bool
  default     = false
}

variable "enable_rbac" {
  description = "Set true to enable granular role-based access control"
  type        = bool
  default     = false
}

variable "options" {
  description = "A set of key/value options pairs used to configure the behavior of Data Fusion instance"
  type        = map(any)
  default     = {}
}

variable "data_fusion_version" {
  description = "Current version of the Data Fusion"
  type        = string
  default     = ""
}

variable "private_instance" {
  description = "Specifies whether the Data Fusion instance should be private"
  type        = bool
  default     = false
}

variable "dataproc_service_account" {
  description = "User-managed service account to set on Dataproc self cluster"
  type        = string
  default     = ""
}

variable "zone" {
  description = "Name of the zone in which the Data Fusion instance will be created"
  type        = string
  default     = ""
}

variable "accelerators" {
  description = "List of accelerators enabled for this CDF instance"
  type        = map(any)
  default     = {}

  # object definition

  # {
  #   accelerator_type = string # required, valid values are CDC, HEALTHCARE, CCAI_INSIGHTS
  #   state            = bool # required 
  # }
}

variable "crypto_key_config" {
  description = "The crypto key configuration"
  type        = map(any)
  default     = {}

  # object definition

  # {
  #   key_reference = string # required
  # }
}

variable "event_publish_config" {
  description = "Option to enable and pass metadata for event publishing"
  type        = map(any)
  default     = {}

  # object definition

  # {
  #   enabled = bool # required
  #   topic   = String # required
  # }
}

variable "network_config" {
  description = "Object"
  type        = map(any)
  default     = {}

  # object definition

  # {
  #   ip_allocation = string # required
  #   network       = String # required
  # }
}
