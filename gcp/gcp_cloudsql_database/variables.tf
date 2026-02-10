#Official Doc: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/sql_database#attributes-reference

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
  description = "The name of the database in the Cloud SQL instance."
  type        = string
}

variable "instance" {
  description = "The name of the Cloud SQL instance."
  type        = string
}

#######################################
# Optional resource variables section #
#######################################
variable "charset" {
  description = "The charset value"
  type        = string
  default     = ""
}

variable "collation" {
  description = "The collation value"
  type        = string
  default     = ""
}

variable "deletion_policy" {
  description = "The deletion policy for the database"
  type        = string
  default     = "DELETE"
}
