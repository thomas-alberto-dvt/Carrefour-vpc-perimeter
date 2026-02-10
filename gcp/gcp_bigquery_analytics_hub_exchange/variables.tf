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

variable "data_exchange_id" {
    description = "The ID of the data exchange. Must contain only Unicode letters, numbers (0-9), underscores (_). Should not use characters that require URL-escaping, or characters outside of ASCII, spaces."
    type = string
}

variable "location" {
    description = "The name of the location this data exchange. Can be a Region or Multi-region(EU)"
    type = string
}

variable "display_name" {
    description = "Human-readable display name of the data exchange. Must contain only Unicode letters, numbers (0-9), underscores (_), dashes (-), spaces ( ), and must not start or end with spaces."
    type = string
}

#######################################
# Optional resource variables section #
#######################################

variable "description" {
    description = "Description of the data exchange."
    type = string
    default = ""
}

variable "primary_contact" {
    description = "Email or URL of the primary point of contact of the data exchange."
    type = string
    default = ""
}

variable "documentation" {
    description = "Documentation describing the data exchange."
    type = string
    default = ""
}

variable "icon" {
    description = "Base64 encoded image representing the data exchange."
    type = string
    default = ""
}

#variable "sharing_environment_config" {
#    description = "Configurable data sharing environment option for a data exchange. This field is required for data clean room exchanges."
#    type = map(any)
#    default = {}
#}

#########################
# IAM variables section #
#########################
variable "owner_group" {
    description = "List of groups that has owner role"
    type = list(string)
    default = []
}

variable "owner_sa" {
    description = "List of service accounts that has owner role"
    type = list(string)
    default = []
}

variable "publisher_group" {
    description = "List of groups that has publisher role"
    type = list(string)
    default = []
}

variable "publisher_sa" {
    description = "List of service accounts that has publisher role"
    type = list(string)
    default = []
}

variable "subscriber_group" {
    description = "List of groups that has subscriber role"
    type = list(string)
    default = []
}

variable "subscriber_sa" {
    description = "List of service accounts that has subscriber role"
    type = list(string)
    default = []
}