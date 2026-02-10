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

variable "glossary_display_name" {
  description = "Display name for the glossary"
  type        = string
}

variable "glossary_location" {
  description = "Location where the Dataplex glossary will be created"
  type        = string
}

variable "glossary_id" {
  description = "The unique ID of the Dataplex glossary"
  type        = string
}

variable "categories" {
  description = "Map of categories, including nested terms, used by for_each in the native module."
  type = map(object({
    display_name = string
    description  = string
    terms        = map(object({
      display_name = string
      description  = string
    }))
  }))
  default = {} 
}

variable "terms_flat" {
  description = "Flattened map of all terms from all categories, used by for_each in the native module."
  type = map(object({
    category_id  = string
    term_id      = string
    display_name = string
    description  = string
  }))
  default = {}
}

#######################################
# Optional resource variables section #
#######################################

variable "glossary_description" {
  description = "Optional description for the glossary"
  type        = string
  default     = ""
}

variable "glossary_labels" {
  description = "Optional labels for the glossary, inherited by Category and Term"
  type        = map(string)
  default     = {}
}

variable "glossary_timeouts" {
  description = "Terraform timeouts configuration for glossary operations"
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

variable "category_timeouts" {
  description = "Terraform timeouts configuration for category operations"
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

variable "term_timeouts" {
  description = "Terraform timeouts configuration for term operations"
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
