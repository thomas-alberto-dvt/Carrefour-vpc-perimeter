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

variable "display_name" {
  description = "User-friendly display name for the transfer config."
  type        = string
}

variable "data_source_id" {
  description = "The data source ID. For example, 'google_cloud_storage'."
  type        = string
}

variable "params" {
  description = "Parameters specific to the data source. Format depends on the data source."
  type        = any
}

variable "destination_dataset_id" {
  description = "BigQuery dataset ID where data will be loaded"
  type        = string
}

variable "location" {
  description = "The geographic location where the transfer config should reside (e.g., 'us', 'europe-west1')."
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "schedule" {  
  description = "Data transfer schedule in cron format or keywords like 'every 24 hours'."  
  type        = string  
  default     = ""  
}  

variable "schedule_options" {  
  description = "Scheduling options for the transfer configuration."  
  type = object({  
    disable_auto_scheduling = bool  
    start_time              = string  
    end_time                = string  
  })  
  default = {  
    disable_auto_scheduling = false  
    start_time              = ""  
    end_time                = ""  
  }  
}  

variable "email_preferences" {
  description = "Email preferences for transfer run notifications. Only 'enable_failure_email' is supported."
  type = object({
    enable_failure_email = bool
  })
  default = {
    enable_failure_email = false
  }
}

variable "notification_pubsub_topic" {
  description = "Pub/Sub topic for transfer run notifications. Must be in 'projects/{project}/topics/{topic}' format."
  type        = string
  default     = ""
}

variable "data_refresh_window_days" {
  description = "The number of days to look back to automatically refresh data. Must be non-negative."
  type        = number
  default     = 0
}

variable "encryption_configuration" {
  description = "Custom encryption configuration (using a KMS key)."
  type = object({
    kms_key_name = string
  })
  default = {
    kms_key_name = ""
  }
}

variable "disabled" {
  description = "When set to true, no runs are scheduled for a given transfer."
  type        = bool
  default     = false
}

#variable "sensitive_params" {
#  description = "Sensitive parameters passed to the transfer config. These will not be displayed in logs or state."
#  type = object({
#    secret_access_key = string
#  })
#  default = {
#    secret_access_key = ""
#  }
#}

variable "service_account_name" {
  description = "Service account email used to run the transfer. If not set, the default is used."
  type        = string
  default     = ""
}

#variable "timeouts" {
#  description = "Terraform timeouts configuration for create/update/delete operations."
#  type = object({
#    create = string
#    update = string
#    delete = string
#  })
#  default = {
#    create = "30m"
#    update = "30m"
#    delete = "30m"
#  }
#}
