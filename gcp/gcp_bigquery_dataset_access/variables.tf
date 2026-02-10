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

variable "role" {
  description = "Describes the rights granted to the user specified by the other member of the access object, support basic and predefined roles"
  type        = string
  default     = ""
}

variable "domain" {
  description = "A domain to grant access to. Any users signed in with the domain specified will be granted the specified access"
  type        = string
  default     = ""
}

variable "group_by_email" {
  description = "An email address of a Google Group to grant access to"
  type        = string
  default     = ""
}

variable "user_by_email" {
  description = "An email address of a user to grant access to"
  type        = string
  default     = ""
}

variable "special_group" {
  description = "A special group to grant access to. Valid values are: projectOwners, projectReaders, projectWriters, allAuthenticatedUsers"
  type        = string
  default     = ""
}

variable "iam_member" {
  description = "Some other type of member that appears in the IAM Policy but isn't a user, group, domain, or special group"
  type        = string
  default     = ""
}

variable "view" {
  description = "A view from a different dataset to grant access to"
  type        = map(string)
  default     = {}

  # object definition

  # view = object({  # optional, default {}
  #   project_id = string  # required
  #   dataset_id = string  # required
  #   table_id   = string  # required
  # })
}

variable "dataset" {
  description = "Grants all resources of particular types in a particular dataset read access to the current dataset"
  type        = map(string)
  default     = {}

  # object definition

  # dataset = object({  # optional, default {}
  #   project_id   = string  # required
  #   dataset_id   = string  # required
  #   target_types = string  # not available
  # })
}

variable "routine" {
  description = "A routine from a different dataset to grant access to"
  type        = map(string)
  default     = {}

  # object definition

  #  routine = object({  # optional, default {}
  #    project_id = string  # required
  #    dataset_id = string  # required
  #    routine_id = string  # required
  #  })
}
