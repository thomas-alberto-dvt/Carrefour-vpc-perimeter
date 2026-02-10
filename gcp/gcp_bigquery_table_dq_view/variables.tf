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
  description = "The dataset ID to create the table in"
  type        = string
}

variable "table_id" {
  description = "A unique ID for the resource"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "description" {
  description = "A user-friendly description of the dataset"
  type        = string
  default     = ""
}

variable "friendly_name" {
  description = "A descriptive name for the table, if empty same value as table_id will be applied"
  type        = string
  default     = ""
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the created resources"
  type        = map(any)
  default     = {}
}

variable "expiration_time" {
  description = "The time when this table expires, in milliseconds since the epoch"
  type        = number
  default     = 0
}

variable "clustering" {
  description = "value"
  type        = list(any)
  default     = []
}

variable "deletion_protection" {
  description = "Whether or not to allow Terraform to destroy the instance"
  type        = bool
  default     = true
}

variable "schema" {
  description = "A JSON schema for the table"
  type        = string
  default     = ""
}

variable "encryption_configuration" {
  description = "The self link or full name of a key which should be used to encrypt this table"
  type        = map(any)
  default     = {}

  # object definition

  # encryption_configuration = object({
  #   kms_key_name = number  # optional, default ""
  # })
}

variable "require_partition_filter" {
  description = "If set to true, queries over this table require a partition filter that can be used for partition elimination to be specified"
  type        = bool
  default     = false
}

variable "time_partitioning" {
  description = "If specified, configures time-based partitioning for this table"
  type        = map(any)
  default     = {}

  # object definition

  # time_partitioning = object({
  #   type                     = string  # required, valid values are DAY, HOUR, MONTH, YEAR
  #   expiration_ms            = number  # optional, default 0
  #   field                    = string  # optional, default ""
  #   require_partition_filter = bool    # optional, default false
  # })
}

variable "range_partitioning" {
  description = "If specified, configures range-based partitioning for this table"
  type        = map(any)
  default     = {}

  # object definition

  # range_partitioning = object({
  #   field = string  # required
  #   range = object({
  #     start    = number  # required
  #     end      = number  # required
  #     interval = number  # required
  #   })
  # })
}

variable "view" {
  description = "If specified, configures this table as a view"
  type        = map(any)
  default     = {}

  # object definition

  # view = object({
  #   query          = string  # required
  #   use_legacy_sql = bool  # optional, default true
  # })
}

variable "materialized_view" {
  description = "If specified, configures this table as a materialized view"
  type        = map(any)
  default     = {}

  # object definition

  # view = object({
  #   query               = string  # required
  #   enable_refresh      = bool    # optional, default true
  #   refresh_interval_ms = number  # optional, default 1800000
  # })
}
