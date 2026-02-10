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

variable "dataset_id" {
  description = "A unique ID for this dataset"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "region" {
  description = "The geographic location where the dataset should reside"
  type        = string
  default     = "EU"
}

variable "friendly_name" {
  description = "A descriptive name for the dataset, if empty same value as dataset_id will be applied"
  type        = string
  default     = ""
}

variable "description" {
  description = "A user-friendly description of the dataset"
  type        = string
  default     = ""
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the created resources"
  type        = map(any)
  default     = {}
}

variable "max_time_travel_hours" {
  description = "Defines the time travel window in hours. The value can be from 48 to 168 hours (2 to 7 days)"
  type        = number
  default     = 168
}

variable "delete_contents_on_destroy" {
  description = "If set to true, delete all the tables in the dataset when destroying the resource; otherwise, destroying the resource will fail if tables are present"
  type        = bool
  default     = false
}

variable "default_table_expiration_ms" {
  description = "The default lifetime of all tables in the dataset, in milliseconds. The minimum value is 3600000 milliseconds (one hour)"
  type        = number
  default     = 0
}

variable "default_partition_expiration_ms" {
  description = "The default partition expiration for all partitioned tables in the dataset, in milliseconds"
  type        = number
  default     = 0
}

variable "access" {
  description = "A map of objects that define dataset access for one or more entities"
  type        = any
  default     = {}

  # object definition

  # my access = object({
  #   domain         = string  # optional, default ""
  #   group_by_email = string  # optional, default ""
  #   special_group  = string  # optional, default "", valid values are projectOwners, projectReaders, projectWriters, allAuthenticatedUsers
  #   user_by_email  = string  # optional, default ""
  #   role           = string  # optional, default ""

  #   view = object({  # optional, default {}
  #     project_id = string  # required
  #     dataset_id = string  # required
  #     table_id   = string  # required
  #   })

  #   dataset = object({  # optional, default {}
  #     project_id   = string  # required
  #     dataset_id   = string  # required
  #     target_types = string  # required
  #   })

  #   routine = object({  # optional, default {}
  #     project_id = string  # required
  #     dataset_id = string  # required
  #     routine_id = string  # required
  #   })
  # })
}
