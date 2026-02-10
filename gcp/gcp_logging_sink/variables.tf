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
  description = "Sink name"
  type        = string
}

variable "destination" {
  description = "Name of the destination sink"
  type        = string

  # Can be a Cloud Storage bucket, a PubSub topic, a BigQuery dataset or a Cloud Logging bucket

  # storage.googleapis.com/[GCS_BUCKET]
  # bigquery.googleapis.com/projects/[PROJECT_ID]/datasets/[DATASET]
  # pubsub.googleapis.com/projects/[PROJECT_ID]/topics/[TOPIC_ID]
  # logging.googleapis.com/projects/[PROJECT_ID]]/locations/global/buckets/[BUCKET_ID]
}

########################################
# Required sink type variables section #
########################################

variable "destination_type" {
  description = "Type of resource to route the logging sink. Valid values are storage, bigquery, pubsub or logging"
  type        = string
  default     = "pubsub"
}

variable "sink_type" {
  description = "Type of sink to deploy, only 4 values are valid: billing, organization, forlder or project. Default is project"
  type        = string
  default     = "project"
}

variable "folder" {
  description = "The folder to be exported to the sink, required is sink_type is folder"
  type        = string
  default     = ""
}

variable "org_id" {
  description = "The numeric ID of the organization to be exported to the sink, required is sink_type is organization"
  type        = string
  default     = ""
}

variable "billing_account" {
  description = "The billing account exported to the sink, required is sink_type is billing"
  type        = string
  default     = ""
}

#######################################
# Optional resource variables section #
#######################################

variable "include_children" {
  description = "Whether or not to include children levels in the sink export"
  type        = bool
  default     = false
}

variable "description" {
  description = "Sink description"
  type        = string
  default     = ""
}

variable "disabled" {
  description = "If set to True, then this sink is disabled and it does not export any log entries"
  type        = bool
  default     = false
}

variable "filter" {
  description = "The filter to apply when exporting logs. Only log entries that match the filter are exported"
  type        = string
  default     = ""

  # https://cloud.google.com/logging/docs/view/building-queries
}

variable "unique_writer_identity" {
  description = "Whether or not to create a unique identity associated with this sink"
  type        = bool
  default     = false
}

variable "use_partitioned_tables" {
  description = "Whether to use BigQuery's partition tables"
  type        = bool
  default     = false
}

variable "exclusions" {
  description = "value"
  type        = map(any)
  default     = {}

  # example of used fields

  # type = map(object({
  #   description = string  # optional
  #   filter      = string  # required  
  #   disabled    = bool    # optional
  # }))
}
