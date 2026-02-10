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

variable "policy_id" {
  description = "The policy id"
  type        = string
}

##############################
# Optional variables section #
##############################
variable "worker_config" {
  description = "Describes how the autoscaler will operate for primary workers"
  type        = any
  default     = {}

  # default = object({
  #   max_instances = number
  #   min_instances = number
  #   weight        = number
  # })
}

variable "secondary_worker_config" {
  description = "Describes how the autoscaler will operate for secondary workers"
  type        = any
  default     = {}

  # default = object({
  #   max_instances = number
  #   min_instances = number
  #   weight        = number
  # })
}

variable "basic_algorithm" {
  description = "Basic algorithm for autoscaling"
  type        = any
  default     = {}

  # default = object({
  #   cooldown_period = string
  #   yarn_config = object({
  #     graceful_decommission_timeout  = string
  #     scale_up_factor                = number
  #     scale_down_factor              = number
  #     scale_up_min_worker_fraction   = number
  #     scale_down_min_worker_fraction = number
  #   })
  # })
}
