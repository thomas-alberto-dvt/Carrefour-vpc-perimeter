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
  description = "value"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "description" {
  description = "A human-readable description of the resource"
  type        = string
  default     = "Certificate Map"
}

variable "labels" {
  description = "Set of labels associated with a Certificate Map resource"
  type        = map(string)
  default     = {}
}
