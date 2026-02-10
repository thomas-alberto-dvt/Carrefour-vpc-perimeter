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

#######################################
# Optional resource variables section #
#######################################

variable "connection_id" {
  description = "Optional connection id that should be assigned to the created connection"
  type        = string
  default     = ""
}

variable "location" {
  description = "The geographic location where the connection should reside"
  type        = string
  default     = "EU"
}

variable "friendly_name" {
  description = "A descriptive name for the connection"
  type        = string
  default     = ""
}

variable "description" {
  description = "A descriptive description for the connection"
  type        = string
  default     = ""
}

variable "kms_key_name" {
  description = "The Cloud KMS key that is used for encryption"
  type        = string
  default     = ""
}

variable "cloud_sql" {
  description = "Connection properties specific to the Cloud SQL"
  type        = any
  default     = {}

  # example of used fields

  # type = map(object({
  #   instance_id = string # required 
  #   database    = string # required
  #   type        = string   # required | Possible values are: DATABASE_TYPE_UNSPECIFIED, POSTGRES, MYSQL
  # }))
}

variable "username" {
  description = "The username for cloudsql connection"
  type        = string
  default     = ""
}

variable "password" {
  description = "The password for cloudsql connection"
  type        = string
  default     = ""
}

variable "aws" {
  description = "Connection properties specific to Amazon Web Services"
  type        = any
  default     = {}

  # example of used fields

  # type = map(object({
  #   access_role = map of objects # required
  # }))
}

variable "azure" {
  description = "Container for connection properties specific to Azure"
  type        = any
  default     = {}

  # example of used fields

  # type = map(object({
  #   customer_tenant_id              = string # required
  #   federated_application_client_id = string # optional
  # }))
}

variable "cloud_spanner" {
  description = "Connection properties specific to Cloud Spanner Structure"
  type        = any
  default     = {}

  # example of used fields

  # type = map(object({
  #   database        = string # required
  #   use_parallelism = bool # optional
  #   max_parallelism = number # optional | useParallelism and useDataBoost must be set when setting max parallelism
  #   use_data_boost  = bool # optional | useParallelism must be set when using data boost
  #   database_role   = string # optional
  # }))
}

variable "spark" {
  description = "Container for connection properties to execute stored procedures for Apache Spark"
  type        = any
  default     = {}

  # example of used fields

  # type = map(object({
  #   metastore_service_config    =  map of objects # optional
  #   spark_history_server_config =  map of objects # optional
  # }))
}

variable "cloud_resource" {
  description = "Connection properties specific to Cloud Resource"
  type        = any
  default     = {}
}

