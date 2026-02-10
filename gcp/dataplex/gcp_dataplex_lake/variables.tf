##########################################
# Required environment variables section #
##########################################
variable "project" {
  description = "GCP project name."
  type        = string
}

##########################################
# Required resource variables section    #
##########################################
variable "location" {
  description = "The location of the Dataplex lake."
  type        = string
}

variable "name" {
  description = "The name of the Dataplex lake."
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "description" {
  description = "Description for the Dataplex lake."
  type        = string
  default     = ""
}

variable "display_name" {
  description = "User-friendly display name for the Dataplex lake."
  type        = string
  default     = ""
}

variable "labels" {
  description = "User-defined labels for the lake."
  type        = map(string)
  default     = {}
}


variable "metastore" {
  description = "Dataproc Metastore configuration for the lake."
  type = object({
    service = optional(string, "")
  })
  default = {}
}


variable "timeouts" {
  description = "Timeout settings for create, update, and delete operations.."
  type = object({
    create = string
    update = string
    delete = string
  })
  default = {
    create = "20m"
    update = "20m"
    delete = "20m"
  }
}



