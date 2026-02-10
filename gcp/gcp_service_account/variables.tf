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
variable "account_id" {
  description = "The account id that is used to generate the service account email address and a stable unique id"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################
variable "display_name" {
  description = "The display name for the service account"
  type        = string
  default     = ""
}

variable "description" {
  description = "A text description of the service account"
  type        = string
  default     = ""
}

variable "disabled" {
  description = "Whether a service account is disabled or not"
  type        = bool
  default     = false
}
