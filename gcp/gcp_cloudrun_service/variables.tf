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
  description = ""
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
  #   ** not available **
  #   secret_mount_mode = string # optional, Mode bits to use on this file, must be a value between 0000 and 0777, default 0644
  # }))
}

# Service & revision configuration
variable "service_labels" {
  description = "A set of key/value label pairs to assign to the service"
  type        = map(string)
  default     = {}
}

variable "service_annotations" {
  type        = map(string)
  description = "Annotations to the service"
  default     = {}
}

variable "template_labels" {
  description = "A set of key/value label pairs to assign to the container metadata"
  type        = map(string)
  default     = {}
}

variable "template_annotations" {
  type        = map(string)
  description = "Annotations to the container metadata"
  default     = {}
}

# Resources configuration
variable "resource_requests" {
  description = "Resource requests to the container"
  type        = map(string)
  default = {
    "cpu"    = "1000m" # cpu = (core count * 1000)m
    "memory" = "512Mi" # memory = (size) in Mi/Gi
  }
}

variable "resource_limits" {
  description = "Resource limits to the container"
  type        = map(string)
  default     = null
}

variable "min_scale" {
  description = "Minimum number of containers requested to run"
  type        = number
  default     = 0
}

variable "max_scale" {
  description = "Maximum number of containers requested to run"
  type        = number
  default     = 100
}

variable "cloud_run_gen" {
  description = "Cloud Run Execution Environment. Valid values 'gen1' or 'gen2'"
  type        = string
  default     = "gen2"
}

variable "cloud_sql_connection_name" {
  description = "Cloud SQL instance ID to connect"
  type        = string
  default     = null
}

variable "cpu_always_allocated" {
  description = "Set to true if cpu allways allocated is necesary"
  type        = bool
  default     = false
}

variable "startup_cpu_boost" {
  description = "Set to true if double cpu at startup is necesary"
  type        = bool
  default     = false
}

variable "ingress" {
  description = "Set the ingress traffic sources allowed to call the service. Valid values 'all' (default), 'internal' and 'internal-and-cloud-load-balancing'"
  type        = string
  default     = "all"
}

variable "vpc_access_connector" {
  description = "Serverless VPC access name or resource in the following form 'projects/{project}/locations/{region}/connectors/{name}'"
  type        = string
  default     = ""
}

variable "vpc_access_egress" {
  description = "VPC connector egress if vpc_access_connector is setted. Valid values 'all-traffic' or 'private-ranges-only'"
  type        = string
  default     = "all-traffic"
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

variable "container_concurrency" {
  type        = number
  description = "Number of maximum concurrent requests per instance"
  default     = 80
}

variable "timeout_seconds" {
  type        = number
  description = "Specifies the time (in seconds) within which a response must be returned. Default 300, maximum 3600"
  default     = 300
}

variable "startup_probe" {
  type        = any
  description = "Startup probe of application within the container"
  default     = {}

  # example of used fields

  # type = object({
  #   initial_delay_seconds = number  # optional, default 0, minimum 0, maximum 240
  #   timeout_seconds       = number  # optional, default 1, minimum 1, maximum 3600
  #   period_seconds        = number  # optional, default 10, maximum 240
  #   failure_threshold     = number  # optional, default 3, minimum 1
  #
  #   http_get = object({             # optional, required if tcp_socket is not declared
  #     path = string                 # optional
  #     http_headers = list(object({  # optional
  #       name  = string              # required
  #       value = string              # required
  #     }))
  #   })
  #   tcp_socket = object({           # optional, required if http_get is not declared
  #     port = number                 # required
  #   })
  # })
}

variable "liveness_probe" {
  type        = any
  description = "Periodic probe of container liveness"
  default     = {}

  # example of used fields

  # type = object({
  #   initial_delay_seconds = number  # optional, default 0, minimum 0, maximum 240
  #   timeout_seconds       = number  # optional, default 1, minimum 1, maximum 3600
  #   period_seconds        = number  # optional, default 10, maximum 240
  #   failure_threshold     = number  # optional, default 3, minimum 1
  #
  #   http_get = object({             # optional, required if tcp_socket is not declared
  #     path = string                 # optional
  #     http_headers = list(object({  # optional
  #       name  = string              # required
  #       value = string              # required
  #     }))
  #   })
  # })
}

variable "traffic" {
  description = "specifies how to distribute traffic over a collection of revisions"
  type = map(object({
    revision_name   = string
    percent         = number
    latest_revision = bool
  }))
  default = {
    default = {
      latest_revision = true
      percent         = 100
      revision_name   = ""
    }
  }
}

# Still in private preview
# variable sessionAffinity {
#   description = "Set to true if session affinity is required"
#   type        = bool
#   default     = false
# }
