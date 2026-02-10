##########################################
# Required environment variables section #
##########################################

variable "project" {
  description = "GCP project name"
  type        = string
}

variable "region" {
  description = "GCP Region to deploy the scheduler job"
  type        = string
}

#######################################
# Required resource variables section #
#######################################

variable "name" {
  description = "The name of the job"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "description" {
  description = "A human-readable description for the job"
  type        = string
  default     = ""
}

variable "schedule" {
  description = "Describes the schedule on which the job will be executed"
  type        = string
  default     = ""
}

variable "time_zone" {
  description = "Specifies the time zone to be used in interpreting schedule"
  type        = string
  default     = "Europe/Madrid"
}

variable "paused" {
  description = "Sets the job to a paused state."
  type        = bool
  default     = false
}

variable "attempt_deadline" {
  description = "The deadline for job attempts in seconds"
  type        = number
  default     = 15
}

variable "retry_config" {
  description = "By default, if a job does not complete successfully, meaning that an acknowledgement is not received from the handler, then it will be retried with exponential backoff according to the settings"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   retry_count          = number  # optional
  #   max_retry_duration   = number  # optional, in seconds
  #   min_backoff_duration = number  # optional, in seconds
  #   max_backoff_duration = number  # optional, in seconds
  #   max_doublings        = number  # optional
  # })
}

variable "pubsub_target" {
  description = "Pub/Sub target If the job providers a Pub/Sub target the cron will publish a message to the provided topic"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   topic_name = string  # required, valid format is projects/my-project/topics/my-topic
  #   data       = string  # optional
  #   attributes = map(string)  # optional
  # })

  # The message payload for PubsubMessage. Pubsub message must contain either non-empty data, or at least one attribute
}

variable "http_target" {
  description = "default"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   uri         = string  # required
  #   http_method = string  # optional
  #   body        = string  # optional
  #   headers     = map(string)  # optional
  #   oauth_token = object({  # optional
  #     service_account_email = string  # required
  #     scope                 = string  # optional
  #   })
  #   oidc_token  = object({  # optional
  #     service_account_email = string  # required
  #     audience              = string  # optional
  #   })
  # })
}
