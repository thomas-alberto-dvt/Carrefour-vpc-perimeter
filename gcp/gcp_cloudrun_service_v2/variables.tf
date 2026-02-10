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

##############################
# Optional variables section #
##############################
variable "deletion_protection" {
  description = "Whether or not to allow Terraform to destroy the service"
  type        = bool
  default     = true
}

# Service configuration
variable "description" {
  description = "Description of the service"
  type        = string
  default     = ""
}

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

variable "client" {
  description = "value"
  type        = string
  default     = ""
}

variable "client_version" {
  description = "value"
  type        = string
  default     = ""
}

variable "launch_stage" {
  description = "The launch stage as defined by Google Cloud Platform Launch Stages"
  type        = string
  default     = "GA"
}

variable "scaling" {
  description = "Scaling settings that apply to the whole service"
  type = object({
    min_instance_count    = optional(number, -1)
    scaling_mode          = optional(string, "AUTOMATIC")
    manual_instance_count = optional(string, -1)
  })
  default = {}
}

variable "ingress" {
  description = "Set the ingress traffic sources allowed to call the service. Valid values 'INGRESS_TRAFFIC_ALL' (default), 'INGRESS_TRAFFIC_INTERNAL_ONLY' and 'INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER'"
  type        = string
  default     = "INGRESS_TRAFFIC_ALL"
}

variable "iap_enabled" {
  description = "Used to enable/disable IAP for the service."
  type        = bool
  default     = false
}

variable "default_uri_disabled" {
  description = "Disables public resolution of the default URI of this service."
  type        = bool
  default     = false
}

variable "invoker_iam_disabled" {
  description = "Disables IAM permission check for run.routes.invoke for callers of this service"
  type        = bool
  default     = false
}

# template configuration
variable "revision" {
  description = "The unique name for the revision."
  type        = string
  default     = ""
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

variable "service_account_name" {
  description = "Email address of the IAM service account associated with the revision of the service"
  type        = string
  default     = ""
}

variable "execution_environment" {
  description = "Cloud Run Execution Environment. Valid values 'EXECUTION_ENVIRONMENT_GEN1' or 'EXECUTION_ENVIRONMENT_GEN2'"
  type        = string
  default     = "EXECUTION_ENVIRONMENT_GEN2"
}

variable "timeout" {
  type        = string
  description = "Specifies the time (in seconds) within which a response must be returned. Default 300, maximum 3600"
  default     = "300s"
}

variable "session_affinity" {
  description = "Set to true if session affinity is required"
  type        = bool
  default     = false
}

variable "max_instance_request_concurrency" {
  type        = number
  description = "Number of maximum concurrent requests per instance"
  default     = 80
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

variable "network_interfaces" {
  description = "Direct VPC egress settings."
  type = list(object({
    network    = optional(string)
    subnetwork = optional(string)
    tags       = optional(list(string), [])
  }))
  default = []
}

# containers configuration
variable "containers" {
  description = "Holds the containers that define the unit of execution for this Service"
  type        = any
  default     = {}

  # Object example

  # type = map(object({
  #   image             = string # Container Registry URL of the image that will be used in the cloudrun service
  #   command           = string
  #   args              = string
  #   working_dir       = string
  #   startup_cpu_boost = bool
  #   cpu_idle          = bool
  #   limits = object({
  #     cpu    = string
  #     memory = string
  #   })
  #   ports = object({
  #     name = string # valid values are http1 or h2c
  #     port = number
  #   })
  #   env_vars = map(string)
  #   secret_env_vars = map(object({
  #     secret_name    = string
  #     secret_version = string
  #   }))
  #   secret_volumes = map(object({
  #     secret_name       = string
  #     secret_version    = string
  #     secret_mount_mode = string
  #     mount_path        = string
  #     mount_name        = string
  #   }))
  #   memory_volumes = map(object({
  #     medium     = string
  #     size_limit = string
  #     mount_path = string
  #   }))
  #   gcs_volumes = map(object({
  #     bucket_name = string
  #     mount_path  = string
  #     read_only   = bool
  #   }))
  #   nfs_volumes = map(object({
  #     nfs_server = string
  #     nfs_path   = string
  #     mount_path = string
  #     read_only  = bool
  #   }))
  #   startup_probe = object({
  #     initial_delay_seconds = number # optional, default 0, minimum 0, maximum 240
  #     timeout_seconds       = number # optional, default 1, minimum 1, maximum 3600
  #     period_seconds        = number # optional, default 10, maximum 240
  #     failure_threshold     = number # optional, default 3, minimum 1
  #     http_get = object({            # optional, required if tcp_socket is not declared
  #       path = string                # optional
  #       port = number                # optional
  #       http_headers = list(object({ # optional
  #         name  = string             # required
  #         value = string             # required
  #       }))
  #     })
  #     tcp_socket = object({ # optional, it will be ignored if http_get is declared
  #       port = number       # required
  #     })
  #     grpc = = object({  # optional
  #       port    = number # required
  #       service = str    # optional
  #     })
  #   })
  #   liveness_probe = object({
  #     initial_delay_seconds = number # optional, default 0, minimum 0, maximum 240
  #     timeout_seconds       = number # optional, default 1, minimum 1, maximum 3600
  #     period_seconds        = number # optional, default 10, maximum 240
  #     failure_threshold     = number # optional, default 3, minimum 1
  #     http_get = object({            # optional, required if tcp_socket is not declared
  #       path = string                # optional
  #       port = number                # optional
  #       http_headers = list(object({ # optional
  #         name  = string             # required
  #         value = string             # required
  #       }))
  #     })
  #     tcp_socket = object({ # optional
  #       port = number       # required
  #     })
  #     grpc = = object({  # optional
  #       port    = number # required
  #       service = str    # optional
  #     })
  #   })
  # }))
}

variable "binary_authorization" {
  description = "Whether or not to enable Binary Authorization feature."
  type        = bool
  default     = true
}

# Traffic control
variable "traffic" {
  description = "specifies how to distribute traffic over a collection of revisions"
  type = map(object({
    type     = string # optional, valid values are TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST (default) and TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION
    revision = string
    percent  = number
  }))
  default = {
    default = {
      type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
      revision = ""
      percent  = 100
    }
  }
}
