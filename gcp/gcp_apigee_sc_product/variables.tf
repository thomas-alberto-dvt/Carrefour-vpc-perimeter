variable "name" {
  description = "Name of the product"
  type        = string
}

variable "display_name" {
  description = "Display name of the product"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description of the product"
  type        = string
  default     = ""
}

variable "auto_approval_type" {
  description = "Flag that specifies how API keys are approved to access the APIs defined by the API product"
  type        = bool
  default     = true
}

variable "quota" {
  description = "Number of request messages permitted per app by this API product for the specified quota_interval and quota_time_unit"
  type        = number
  default     = 0
}

variable "quota_interval" {
  description = "Time interval over which the number of request messages is calculated"
  type        = number
  default     = 0
}

variable "quota_time_unit" {
  description = "Time unit defined for the quota_interval. Valid values are: minute, hour, day, month"
  type        = string
  default     = ""
}

variable "api_resources" {
  description = "API resources to be bundled in the API product"
  type        = list(string)
  default     = []
}

variable "environments" {
  description = "Environment names to which the API product is bound"
  type        = list(string)
  default     = []
}

variable "proxies" {
  description = "API proxy names to which this API product is bound"
  type        = list(string)
  default     = []
}

variable "scopes" {
  description = "OAuth scopes that are validated at runtime"
  type        = list(string)
  default     = []
}

variable "attributes" {
  description = "Keys and values to be stored as custom attributes of the product"
  type        = map(string)
  default     = {}
}

variable "operations" {
  description = "A list of Operations supported by this product"
  type = list(object({
    api_source      = optional(string, "")
    path            = optional(string, "/")
    methods         = optional(list(string), [])
    quota           = optional(number, null)
    quota_interval  = optional(number, null)
    quota_time_unit = optional(string, null)
    attributes      = optional(map(string), {})
  }))
  default = []
}

variable "operation_config_type" {
  description = "The Operation config type for the product. Valid values are: proxy or remoteservice"
  type        = string
  default     = "proxy"
}
