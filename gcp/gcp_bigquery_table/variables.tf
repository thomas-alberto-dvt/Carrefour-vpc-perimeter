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
  type        = map(string)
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

variable "max_staleness" {
  description = "Maximum data staleness allowed for queries, in SQL INTERVAL format"
  type        = string
  default     = ""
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

variable "external_data_configuration" {
  description = "Describes the data format, location, and other properties of a table stored outside of BigQuery"
  type        = any
  default     = {}

  # object definition

  # external_data_configuration = object({
  #   autodetect                = bool  # optional, default true
  #   compression               = string  # optional, valid values are NONE (default), GZIP
  #   connection_id             = string  # optional, default ""

  #   ignore_unknown_values     = bool  # optional, default false
  #   max_bad_records           = number  # optional, default 0
  #   schema                    = string  # optional, default ""
  #   source_format             = string  # required, valid values are CSV, GOOGLE_SHEETS, NEWLINE_DELIMITED_JSON, AVRO, PARQUET, ORC, DATASTORE_BACKUP
  #   source_uris               = list(string)  # required
  #   reference_file_schema_uri = string  # optional, default ""
  # })
}

variable "csv_options" {
  description = "Additional properties to set if source_format is set to 'CSV'"
  type        = any
  default     = {}

  # object definition

  # csv_options = object({
  #   quote                 = string  # required, default "\""
  #   allow_jagged_rows     = bool  # optional, default false
  #   allow_quoted_newlines = bool  # optional, default false
  #   encoding              = string  # optional, valid values are UTF-8 (default) or ISO-8859-1
  #   field_delimiter       = string  # optional, default ","
  #   skip_leading_rows     = number  # optional, default 0
  # })
}

variable "json_options" {
  description = "Additional properties to set if source_format is set to 'JSON'"
  type        = any
  default     = {}

  # object definition

  # csv_options = object({
  #   encoding = string  # optional, valid values are UTF-8 (default) UTF-16BE, UTF-16LE, UTF-32BE or UTF-32LE
  # })
}

variable "google_sheets_options" {
  description = "Additional properties to set if source_format is set to 'GOOGLE_SHEETS'"
  type        = any
  default     = {}

  # object definition

  # google_sheets_options = object({
  #   range             = string  # optional, default ""
  #   skip_leading_rows = number  # optional, defualt 0
  # })
}

variable "avro_options" {
  description = "Additional properties to set if source_format is set to 'AVRO'"
  type        = any
  default     = {}

  # object definition

  # avro_options = object({
  #   use_avro_logical_types = bool  # optional, default false
  # })
}

variable "parquet_options" {
  description = "Additional properties to set if source_format is set to 'PARQUET'"
  type        = any
  default     = {}

  # object definition

  # encryption_configuration = object({
  #   enum_as_string        = bool  # optional, default false
  #   enable_list_inference = bool  # optional, default false
  # })
}

variable "hive_partitioning_options" {
  description = "Additional properties to set if source_format is set to 'AVRO'"
  type        = any
  default     = {}

  # object definition

  # encryption_configuration = object({
  #   mode                     = string  # optional, default ""
  #   require_partition_filter = bool  # optional, default false
  #   source_uri_prefix        = string  # optional, default ""
  # })
}

variable "encryption_configuration" {
  description = "The self link or full name of a key which should be used to encrypt this table"
  type        = any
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
  type        = any
  default     = {}

  # object definition

  # time_partitioning = object({
  #   type                     = string  # required, valid values are DAY, HOUR, MONTH, YEAR
  #   expiration_ms            = number  # optional, default 0
  #   field                    = string  # optional, default ""
  #   require_partition_filter = bool    # optional, default false (deprecated)
  # })
}

variable "range_partitioning" {
  description = "If specified, configures range-based partitioning for this table"
  type        = any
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
  type        = any
  default     = {}

  # object definition

  # view = object({
  #   query          = string  # required
  #   use_legacy_sql = bool  # optional, default true
  # })
}

variable "materialized_view" {
  description = "If specified, configures this table as a view"
  type        = any
  default     = {}

  # object definition

  # view = object({
  #   query               = string  # required
  #   enable_refresh      = bool    # optional, default true
  #   refresh_interval_ms = number  # optional, default 1800000
  # })
}
