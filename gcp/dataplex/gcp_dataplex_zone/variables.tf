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

variable "lake" {
  description = "The name of the Dataplex lake."
  type        = string
}

variable "location" {
  description = "The location for the Dataplex Zone ."
  type        = string
}

variable "name" {
  description = "The name of the Dataplex Zone."
  type        = string
}

variable "type" {
  description = "The type of the Dataplex Zone.Possible values: TYPE_UNSPECIFIED, RAW, CURATED"
  type        = string
}


variable "resource_spec" {
  description = "Specification of the resources that can be attached to assets within this Dataplex zone."
  type = object({
    location_type = string
  })
}

variable "discovery_spec" {
  description = "Specification of the discovery feature applied to this Dataplex zone."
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
      disable_type_inference = optional(bool, true)
      encoding               = optional(string, "UTF-8") # UTF-8 or LATIN 1
    }))
  })

}


##############################################
# Optional resource variables section #
##############################################
variable "description" {
  description = "Description for the Dataplex zone."
  type        = string
  default     = ""
}

variable "display_name" {
  description = "User-friendly display name for the Dataplex zone."
  type        = string
  default     = ""
}

variable "labels" {
  description = "User-defined labels for the zone."
  type        = map(string)
  default     = {}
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
