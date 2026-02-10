##########################################
# Required environment variables section #
##########################################

variable "project" {
  description = "GCP project name"
  type        = string
}

##############################################
# Required resource variables section        #
##############################################

variable "data" {
  description = "The resource and entity to scan."
  type = object({
    resource = optional(string,"")
    entity   = optional(string,"")
  })
}

variable "scan_type" {
  description = "Type of DataScan: profile, quality, or discovery."
  type        = string
}

variable "location" {
  description = "The location/region for the DataScan."
  type        = string
}

variable "data_scan_id" {
  description = "Unique identifier for the DataScan."
  type        = string
}

variable "execution_spec" {
  description = "Execution specification for the DataScan. 'trigger' is required. 'field' is optional."
  type = object({
    field = optional(string)
    trigger = object({
      on_demand = optional(object({}))
      schedule = optional(object({
        cron = string
      }))
    })
  })
}

variable "trigger_type" {
  description = "Execution trigger type for the DataScan: either 'on_demand' or 'schedule'."
  type        = string
  default     = "on_demand"

  validation {
    condition     = contains(["on_demand", "schedule"], var.trigger_type)
    error_message = "trigger_type must be either 'on_demand' or 'schedule'."
  }
}


##############################################
# Optional resource variables section        #
##############################################

variable "display_name" {
  description = "User-friendly display name for the DataScan."
  type        = string
  default     = ""
}

variable "description" {
  description = "Description of the DataScan."
  type        = string
  default     = ""
}

variable "labels" {
  description = "Key-value map of labels for the DataScan."
  type        = map(string)
  default     = {}
}

# Data Profile Spec 
variable "data_profile_spec" {
  description = "Data Profile Scan specification."
  type = object({
    sampling_percent = optional(number, 0.0)
    row_filter       = optional(string)
    post_scan_actions = optional(object({
      bigquery_export = optional(object({
        results_table = optional(string)
      }))
    }))
    include_fields = optional(object({
      field_names = list(string)
    }), { field_names = [] })
    exclude_fields = optional(object({
      field_names = list(string)
    }), { field_names = [] })
  })
  default = {}
}


# Data Quality Spec 
variable "data_quality_spec" {
  description = "Data Quality Scan specification."
  type = object({
    sampling_percent           = optional(number, 0.0) #Value can range between 0.0 and 100.0 with up to 3 significant decimal digits
    row_filter                 = optional(string)
    catalog_publishing_enabled = optional(bool, false)

    post_scan_actions = optional(object({
      bigquery_export = optional(object({
        results_table = optional(string)
      }))

      notification_report = optional(object({
        recipients = object({
          emails = list(string) # required if notification_report is provided
        })
        score_threshold_trigger = optional(object({
          score_threshold = optional(number, 0)
        }))
        job_failure_trigger = optional(bool, false)
        job_end_trigger     = optional(bool, false)
      }))
    }))

    rules = optional(list(object({
      column      = optional(string)
      ignore_null = optional(bool, false)
      dimension   = optional(string)
      threshold   = optional(number, 0.0)
      name        = optional(string)
      description = optional(string)
      suspended   = optional(bool, false)

      non_null_expectation = optional(object({}))
      range_expectation = optional(object({
        min_value          = optional(number, 0)
        max_value          = optional(number, 100)
        strict_min_enabled = optional(bool, false)
        strict_max_enabled = optional(bool, false)
      }))
      set_expectation        = optional(object({ values = list(any) }))
      regex_expectation      = optional(object({ regex = string }))
      uniqueness_expectation = optional(object({}))
      statistic_range_expectation = optional(object({
        statistic          = string
        min_value          = optional(number, 0)
        max_value          = optional(number, 100)
        strict_min_enabled = optional(bool, false)
        strict_max_enabled = optional(bool, false)
      }))
      row_condition_expectation   = optional(object({ sql_expression = string }))
      table_condition_expectation = optional(object({ sql_expression = string }))
      sql_assertion               = optional(object({ sql_statement = string }))
    })))
  })
  default = {}
}

# Data Discovery Spec 
variable "data_discovery_spec" {
  description = "Data Discovery Scan specification."
  type = object({
    bigquery_publishing_config = optional(object({
      table_type = optional(string)
      connection = optional(string)
      location   = optional(string)
      project    = optional(string)
    }))
    storage_config = optional(object({
      include_patterns = optional(list(string), [])
      exclude_patterns = optional(list(string), [])
      csv_options = optional(object({
        header_rows             = optional(number, 0)
        delimiter               = optional(string, ",")
        encoding                = optional(string, "UTF-8")
        type_inference_disabled = optional(bool, false)
        quote                   = optional(string, "\"")
      }))
      json_options = optional(object({
        encoding                = optional(string, "UTF-8")
        type_inference_disabled = optional(bool, false)
      }))
    }))
  })
  default = {}
}


variable "create_timeout" {
  description = "Create timeout for the DataScan."
  type        = string
  default     = "30m"
}

variable "update_timeout" {
  description = "Update timeout for the DataScan."
  type        = string
  default     = "30m"
}

variable "delete_timeout" {
  description = "Delete timeout for the DataScan."
  type        = string
  default     = "30m"
}
