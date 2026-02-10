#######################################
# Required resource variables section #
#######################################

variable "project" {
  description = "GCP project name"
  type        = string
}

variable "region" {
  description = "GCP Region to deploy the cloud run job"
  type        = string
}

variable "name" {
  description = "Name for this cloudrun job, should be unique"
  type        = string
}

##############################
# Optional variables section #
##############################
variable "deletion_protection" {
  description = "Whether or not to allow Terraform to destroy the job"
  type        = bool
  default     = true
}

# Job configuration
variable "job_labels" {
  description = "A set of key/value label pairs to assign to the job"
  type        = map(string)
  default     = {}
}

variable "job_annotations" {
  type        = map(string)
  description = "Annotations to the job"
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

# template configuration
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

variable "service_account_name" {
  description = "Email address of the IAM service account associated with the job"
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
  description = "Specifies the time (in seconds) within which a response must be returned. Default 300s, maximum 3600"
  default     = "300s"
}

variable "max_retries" {
  description = "Number of retries allowed per Task, before marking this Task failed"
  type        = number
  default     = 0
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
  #   image             = string # Container Registry URL of the image that will be used in the cloudrun job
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
  #     port = number # default 8080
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
  # }))
}

variable "binary_authorization" {
  description = "Whether or not to enable Binary Authorization feature."
  type        = bool
  default     = true
}
