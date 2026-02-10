##########################################
# Required environment variables section #
##########################################

variable "project" {
  description = "The project ID where the entry group will be created."
  type        = string
}

variable "location" {
  description = "The location of the entry group."
  type        = string
}

#######################################
# Required resource variables section #
#######################################

variable "entry_group_id" {
  description = "The ID of the entry group."
  type        = string
}

############################################
# Optional configuration variables section #
############################################

variable "display_name" {
  description = "A user-friendly name for the entry group."
  type        = string
  default     = ""
}

variable "description" {
  description = "Description of the entry group."
  type        = string
  default     = ""
}

variable "labels" {
  description = "User-defined labels for the entry group."
  type        = map(string)
  default     = {}
}

variable "timeouts" {
  description = "Timeouts configuration for Entry Group operations."
  type        = map(string)
  default     = {
    create = "20m"
    update = "20m"
    delete = "20m"
  }
}
