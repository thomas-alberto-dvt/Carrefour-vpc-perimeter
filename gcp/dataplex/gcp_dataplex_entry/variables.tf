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

variable "entry_type" {
  description = "The resource name of the entry type used to create this entry"
  type        = string
}

variable "entry_group_id" {
  description = "The entry group ID to which this entry belongs"
  type        = string
}

variable "entry_id" {
  description = "The ID of the entry"
  type        = string
}

variable "location" {
  description = "Dataplex location"
  type        = string
}


#######################################
# Optional resource variables section #
#######################################

variable "aspects" {
  description = "List of aspects attached to the entry. Each aspect should have an aspect_key and aspect_data (JSON or map)."
  type = list(object({
    aspect_key  = string
    aspect_data = any
  }))
  default = []
}

variable "parent_entry" {
  description = "Optional parent entry resource name"
  type        = string
  default     = ""
}

variable "fully_qualified_name" {
  description = "Optional FQN for the entry"
  type        = string
  default     = ""

}

variable "entry_source" {
  type = object({
    resource     = optional(string, "")
    system       = optional(string, "")
    platform     = optional(string, "")
    display_name = optional(string, "")
    description  = optional(string, "")
    labels       = optional(map(string), {})
    create_time  = optional(string, "")
    update_time  = optional(string, "")
    location     = optional(string, "")
    ancestors = optional(list(object({
      name = optional(string, "")
      type = optional(string, "")
    })), [])
  })
  default = {}
}


variable "timeouts" {
  description = "Terraform timeouts"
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

