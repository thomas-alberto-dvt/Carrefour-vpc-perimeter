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

variable "aspect_type_id" {
  description = "The Aspect Type ID. Used to identify the Aspect Type within the Dataplex location."
  type        = string
}

variable "location" {
  description = "The geographic location where the Dataplex AspectType should reside (e.g., 'us', 'europe-west1')."
  type        = string

}

#######################################
# Optional resource variables section #
#######################################

variable "description" {
  description = "Description of the Dataplex AspectType."
  type        = string
  default     = ""
}

variable "display_name" {
  description = "User-friendly display name for the Dataplex AspectType."
  type        = string
  default     = ""
}

variable "labels" {
  description = "User-defined labels for the Dataplex AspectType."
  type        = map(string)
  default     = {}
}

variable "metadata_template" {
  description = "MetadataTemplate JSON definition describing the structure of the AspectType."
  type        = string
  default     = ""
}


variable "timeouts" {
  description = "Terraform timeouts configuration for create/update/delete operations."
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


