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
  type    = string
  default = ""
}

#######################################
# Optional resource variables section #
#######################################

variable "service_account_email" {
  description = ""
  type        = string
  default     = ""
}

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

variable "environment_variables" {
  description = "A set of key/value environment variable pairs to assign to the function"
  type        = map(string)
  default     = {}
}

variable "available_memory_mb" {
  description = "Memory (in MB), available to the function"
  type        = number
  default     = 256
}

variable "entry_point" {
  description = "Name of the function that will be executed when the Google Cloud Function is triggered"
  type        = string
  default     = ""
}

variable "timeout" {
  description = "Timeout (in seconds) for the function. Max 540"
  type        = number
  default     = 60
}

variable "event_trigger" {
  description = "A source that fires events in response to a condition in another service"
  type        = any
  default     = {}

  # example of used fields

  # type = map(object({
  #   event_type = string # required https://cloud.google.com/functions/docs/calling?hl=es-419
  #   resource   = strubg # required
  #   retry      = bool   # required, default false
  # }))

  # {
  #   event_type = "google.storage.object.finalize"
  #   resource   = "myBucket"
  #   retry      = false
  # }
}

variable "trigger_http" {
  description = "Boolean variable. Any HTTP request (of a supported type) to the endpoint will trigger function execution"
  type        = bool
  default     = true
}

variable "https_trigger_security_level" {
  description = "The security level for the function"
  type        = bool
  default     = true
}

variable "ingress_settings" {
  description = "String value that controls what traffic can reach the function. Valid values are ALLOW_ALL, ALLOW_INTERNAL_AND_GCLB and ALLOW_INTERNAL_ONLY"
  type        = string
  default     = "ALLOW_ALL"
}

variable "vpc_connector" {
  description = "The VPC Network Connector that this cloud function can connect to"
  type        = string
  default     = ""
}

variable "vpc_connector_egress_settings" {
  description = "The egress settings for the connector, controlling what traffic is diverted through it. Valid values are ALL_TRAFFIC and PRIVATE_RANGES_ONLY"
  type        = string
  default     = "PRIVATE_RANGES_ONLY"
}

variable "source_archive_bucket" {
  description = "The GCS bucket containing the zip archive which contains the function"
  type        = string
  default     = ""
}

variable "source_archive_object" {
  description = "The source archive object (file) in archive bucket"
  type        = string
  default     = ""
}

variable "min_instances" {
  description = "The limit on the minimum number of function instances that may coexist at a given time"
  type        = number
  default     = 0
}

variable "max_instances" {
  description = "The limit on the maximum number of function instances that may coexist at a given time"
  type        = number
  default     = 1
}

variable "secret_env_vars" {
  description = "Secret environment variables configuration"
  type        = any
  default     = {}

  # example of used fields

  # type = map(object({
  #   secret_key     = string # required
  #   secret_version = string # optional, default latest
  # }))

  # "ENV_VAR" = {
  #   secret_key     = "mySecretKey"
  #   secret_version = "latest"
  # }
}

variable "secret_volume_mounts" {
  description = "Secret volumes configuration"
  type        = any
  default     = {}

  # example of used fields

  # type = map(object({
  #   secret_key        = string # required, Secret's key to use
  #   secret_version    = string # optional, Secret's version to use, default "latest"
  #   secret_mount_path = string # required, Container's path to use in the mount point
  #   secret_mount_name = string # required, File name to use in the mount point
  # }))

  # {
  #   secret_key        = "mySecret"
  #   secret_version    = "latest"
  #   secret_mount_path = "/opt/app"
  #   secret_mount_name = "secret.json"
  # }
}
