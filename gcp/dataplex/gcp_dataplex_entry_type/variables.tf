##########################################
# Required environment variables section #
##########################################

variable "project" {
  description = "The project ID where the entry type will be created."
  type        = string
}

variable "location" {
  description = "The location of the entry type."
  type        = string
}

#######################################
# Required resource variables section #
#######################################

variable "entry_type_id" {
  description = "The ID of the entry type."
  type        = string
}

############################################
# Optional configuration variables section #
############################################

variable "display_name" {
  description = "A user-friendly name for the entry type."
  type        = string
  default     = ""
}

variable "description" {
  description = "Description of the entry type."
  type        = string
  default     = ""
}

variable "type_aliases" {
  description = "A list of strings containing categories for the entry type."
  type        = list(string)
  default     = []
}

variable "platform" {
  description = "The platform this entry type belongs to."
  type        = string
  default     = ""
}

variable "system" {
  description = "The system this entry type belongs to."
  type        = string
  default     = ""
}

variable "required_aspects" {
  description = "Aspects required for the entry type."
  type = list(object({
    type = string
  }))
  default = []
}

variable "labels" {
  description = "User-defined labels for the entry type."
  type        = map(string)
  default     = {}
}

variable "timeouts" {
  description = "Timeouts configuration for Entry Type operations."
  type        = map(string)
  default     = {
    create = "20m"
    update = "20m"
    delete = "20m"
  }
}
