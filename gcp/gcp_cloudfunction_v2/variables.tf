#######################################
# Required resource variables section #
#######################################

variable "project" {
  description = "GCP project name"
  type        = string
}

variable "region" {
  description = "GCP Region to deploy the cloud function"
  type        = string
}

variable "name" {
  description = "A user-defined name of the function. Function names must be unique globally"
  type        = string
}

variable "runtime" {
  description = "The runtime in which the function is going to run. Valid values are nodejs16, python39, dotnet3, go116, java11, ruby30, php74..."
  # check de full list here https://cloud.google.com/functions/docs/concepts/execution-environment?hl=es-419#runtimes
  type = string
}

variable "entry_point" {
  description = "Name of the function that will be executed when the Google Cloud Function is triggered"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################
variable "description" {
  description = "Description of the function"
  type        = string
  default     = ""
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the function"
  type        = map(string)
  default     = {}
}

variable "service_account_email" {
  description = "The email of the service account for this function"
  type        = string
  default     = ""
}

# Only one of the variables storage_source or repo_source will be used, repo_source has priority
variable "storage_source" {
  description = "An object which defines the storage code source"
  type        = map(any)
  default     = {}

  # example of used fields

  # type = map(object({
  #   bucket = string # required
  #   object = strubg # required
  # }))
}

variable "repo_source" {
  description = "An object which defines the repository code source"
  type        = map(any)
  default     = {}

  # example of used fields

  # type = map(object({
  #   repo_name  = string  # required
  #   One of the following is required to identify the version
  #   tag_name   = string  # optional, default ""
  #   commit_sha = string  # optional, default ""
  #   repo_dir   = string  # optional, default ""
  # }))
}

variable "timeout_seconds" {
  description = "Timeout (in seconds) for the function. Max 540"
  type        = number
  default     = 60
}

variable "available_memory" {
  description = "Memory available to the function, suported units are k, M, G, Mi, Gi"
  type        = string
  default     = "256M"
}

variable "available_cpu" {
  description = "CPUs, available to the function"
  type        = string
  default     = "1"
}

variable "environment_variables" {
  description = "A set of key/value environment variable pairs to assign to the function"
  type        = map(string)
  default     = {}
}

variable "request_concurrency" {
  description = "Sets the maximum number of concurrent requests that each instance can receive"
  type        = number
  default     = 1
}

variable "min_instances" {
  description = "The limit on the minimum number of function instances that may coexist at a given time"
  type        = number
  default     = 0
}

variable "max_instances" {
  description = "The limit on the maximum number of function instances that may coexist at a given time"
  type        = number
  default     = 10
}

variable "vpc_connector" {
  description = "The VPC Network Connector that this cloud function can connect to"
  type        = string
  default     = ""
}

variable "vpc_connector_egress_settings" {
  description = "The egress settings for the connector, controlling what traffic is diverted through it. Valid values are ALL_TRAFFIC, PRIVATE_RANGES_ONLY and VPC_CONNECTOR_EGRESS_SETTINGS_UNSPECIFIED"
  type        = string
  default     = ""
}

variable "ingress_settings" {
  description = "String value that controls what traffic can reach the function. Valid values are ALLOW_ALL, ALLOW_INTERNAL_AND_GCLB and ALLOW_INTERNAL_ONLY"
  type        = string
  default     = "ALLOW_ALL"
}

variable "secret_env_vars" {
  description = "Secret environment variables configuration"
  type        = any
  default     = {}

  # example of used fields

  # key = map(object({
  #   secret_key     = string # required
  #   secret_version = string # optional, default latest
  # }))
}

variable "secret_volume_mounts" {
  description = "Secret volumes configuration"
  type        = any
  default     = {}

  # example of used fields

  # key = map(object({
  #   secret_key        = string # required, Secret's key to use
  #   secret_version    = string # optional, Secret's version to use, default "latest"
  #   secret_mount_path = string # required, Container's path to use in the mount point
  #   secret_mount_name = string # required, File name to use in the mount point
  # }))
}

variable "event_trigger" {
  description = "A source that fires events in response to a condition in another service"
  type        = any
  default     = {}

  # example of used fields

  # object({
  #   event_type             = string # required https://cloud.google.com/functions/docs/calling?hl=es-419
  #   trigger_region         = string # optional, default the same region as the function
  #   pubsub_topic           = string # optional, default ""
  #   retry                  = bool   # required, default false
  #   event_filters          = map(string) # optional, default {}, key wil be the attribute, and value will be it value
  #   event_filters_pattern  = map(string) # optional, default {}, key wil be the attribute, and value will be it value, aplying match path pattern
  # })
}
