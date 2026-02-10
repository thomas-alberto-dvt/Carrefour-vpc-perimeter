#######################################
# Required resource variables section #
#######################################

variable "project" {
  description = "GCP project name"
  type        = string
}

variable "region" {
  description = "GCP Region to deploy the cloud run service"
  type        = string
}

variable "name" {
  description = "Name for this cloudrun service, should be unique"
  type        = string
}

variable "image" {
  description = "Container Registry URL of the image that will be used in the cloudrun service"
  type        = string
}

##############################
# Optional variables section #
##############################

# environment configuration
variable "service_account_name" {
  description = "Email address of the IAM service account associated with the revision of the service"
  type        = string
  default     = ""
}

variable "working_dir" {
  description = "Container's working directory. If not specified, the container runtime's default will be used"
  type        = string
  default     = ""
}

variable "env_vars" {
  description = "Map of environment variables to inject in the cloudrun service"
  type        = map(string)
  default     = {}

  # The key will be the name of de variable and the value will be the value

  # example:
  # {
  #   "FOO" = "bar"
  # }

  # "FOO" will be the environment variable name and "bar" its value
}

variable "secret_env_vars" {
  description = "Map of objects that represents the secret to inject as environment variable in the cloudrun service"
  type        = map(any)
  default     = {}

  # example of used fields

  # type = map(object({
  #   secret_key     = string
  #   secret_version = string
  # }))

  # The key will be environment variable name and the secret content defined in the object its value
  # example:

  # {
  #   "FOO" = {
  #     "secret_key"     = "my_secret_value"
  #     "secret_varsion" = "latest"
  #   }
  # }

  # "FOO" will be the environment variable name and the content of the latest versión of my_secret_value its value  
}

variable "secret_volume_mounts" {
  description = "List of objects with the info of the secrets to mount as file in the cloudrun service"
  # Keys must be unique within volume_mounts and secret_volume_mounts
  type    = map(any)
  default = {}

  # example of used fields

  # type = map(object({
  #   secret_key        = string # required, Secret's name to use
  #   secret_version    = string # optional, Secret's version to use, default "latest"
  #   secret_mount_path = string # required, Container's path to use in the mount point
  #   secret_mount_name = string # required, File name to use in the mount point
  #   secret_mount_mode = string # optional, Mode bits to use on this file, must be a value between 0000 and 0777, default 0, as container's definition
  # }))
}

variable "gcs_volumes" {
  description = ""
  type        = map(any)
  default     = {}

  # Object example

  # type = map(object({
  #   bucket_name = string
  #   mount_path  = string
  #   read_only   = bool
  # }))  
}

# Service & revision configuration
variable "job_labels" {
  description = "A set of key/value label pairs to assign to the job"
  type        = map(string)
  default     = {}
}

variable "template_labels" {
  description = "A set of key/value label pairs to assign to the container metadata"
  type        = map(string)
  default     = {}
}

# Resources configuration
variable "resource_limits" {
  description = "Resource limits to the container"
  type        = map(string)
  default = {
    "cpu"    = "1000m" # cpu = (core count * 1000)m
    "memory" = "512Mi" # memory = (size) in Mi/Gi
  }
}

variable "cloud_run_gen" {
  description = "Cloud Run Execution Environment. Valid values 'EXECUTION_ENVIRONMENT_GEN1' or 'EXECUTION_ENVIRONMENT_GEN2'"
  type        = string
  default     = "EXECUTION_ENVIRONMENT_GEN2"
}

variable "vpc_access_connector" {
  description = "Serverless VPC access name or resource in the following form 'projects/{project}/locations/{region}/connectors/{name}'"
  type        = string
  default     = ""
}

variable "vpc_access_egress" {
  description = "VPC connector egress if vpc_access_connector is setted. Valid values 'ALL_TRAFFIC' or 'PRIVATE_RANGES_ONLY'"
  type        = string
  default     = "ALL_TRAFFIC"
}

# Startup configuration
variable "container_command" {
  type        = list(string)
  description = "Leave blank to use the ENTRYPOINT command defined in the container image, include these only if image entrypoint should be overwritten"
  default     = []
}

variable "argument" {
  type        = list(string)
  description = "Arguments passed to the ENTRYPOINT command, include these only if image entrypoint needs arguments"
  default     = []
}

# Traffic control
variable "ports" {
  description = "Port which the container listens to (http1 or h2c)"
  type = object({
    name = string # valid values are http1 or h2c
    port = number
  })
  default = {
    name = "http1"
    port = 8080
  }
}

variable "timeout_seconds" {
  type        = number
  description = "Specifies the time (in seconds) within which a response must be returned. Default 300, maximum 3600"
  default     = 300
}

variable "parallelism" {
  description = "Specifies the maximum desired number of tasks the execution should run at given time. Must be <= taskCount"
  type        = number
  default     = 0
}

variable "task_count" {
  description = "Specifies the desired number of tasks the execution should run"
  type        = number
  default     = 1
}

variable "max_retries" {
  description = "Number of retries allowed per Task, before marking this Task failed"
  type        = number
  default     = 1
}
