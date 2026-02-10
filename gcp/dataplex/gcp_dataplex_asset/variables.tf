##########################################
# Required environment variables section #
##########################################
variable "project" {
  description = "GCP project name"
  type        = string
}

##############################################
# Required resource variables section #
##############################################
variable "dataplex_zone" {
  description = "The name of the Dataplex zone."
  type        = string
}

variable "name" {
  type        = string
  description = "Name of the Dataplex asset."
}

variable "location" {
  description = "The location of the Dataplex asset."
  type        = string
}

variable "lake" {
  description = "The name of the Dataplex lake."
  type        = string
}


variable "discovery_spec" {
  description = "Specification of the discovery feature applied to this Dataplex asset."
  type = object({
    enabled          = bool
    exclude_patterns = optional(list(string), [])
    include_patterns = optional(list(string), [])
    schedule         = optional(string, "")

    csv_options = optional(object({
      delimiter              = optional(string, ",")
      disable_type_inference = optional(bool, true)
      encoding               = optional(string, "UTF-8") # UTF-8 or LATIN 1
      header_rows            = optional(number, 0)
    }))

    json_options = optional(object({
      disable_type_inference = optional(bool, false)
      encoding               = optional(string, "UTF-8") # UTF-8 or LATIN 1
    }))
  })
}

variable "resource_spec" {
  description = "Specification of the cloud resource referenced by this asset."
  type = object({
    type             = string
    name             = optional(string, "")
    read_access_mode = optional(string, "")
  })

}

##############################################
# Optional resource variables section #
##############################################
variable "description" {
  description = "Description for the Dataplex Asset."
  type        = string
  default     = ""
}

variable "display_name" {
  description = "User-friendly display name for the Dataplex Asset."
  type        = string
  default     = ""
}

variable "labels" {
  description = "User-defined labels for the Asset."
  type        = map(string)
  default     = {}
}


variable "timeouts" {
  description = "Timeout settings for create, update, and delete operations."
  type = object({
    create = string
    update = string
    delete = string
  })
  default = {
    create = ""
    update = ""
    delete = ""
  }
}
