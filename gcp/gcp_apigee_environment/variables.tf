variable "org_id" {
  description = "The Apigee Organization associated with the Apigee environment group, in the format organizations/{{org_name}}"
  type        = string
}

variable "instance_id" {
  description = "The Apigee instance associated with the Apigee environment, in the format organizations/{{org_name}}/instances/{{instance_name}}"
  type        = string
  default     = ""
}

variable "name" {
  description = "Name of the environment"
  type        = string
}

variable "display_name" {
  description = "Display name of the environment"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description of the environment"
  type        = string
  default     = ""
}

variable "deployment_type" {
  description = "Deployment type supported by the environment. Valid values are: 'DEPLOYMENT_TYPE_UNSPECIFIED', 'PROXY', 'ARCHIVE'"
  type        = string
  default     = "DEPLOYMENT_TYPE_UNSPECIFIED"
}

variable "api_proxy_type" {
  description = "API Proxy type supported by the environment. Valid values are: 'API_PROXY_TYPE_UNSPECIFIED', 'PROGRAMMABLE', 'CONFIGURABLE'"
  type        = string
  default     = "API_PROXY_TYPE_UNSPECIFIED"
}

variable "node_config" {
  description = "NodeConfig for setting the min/max number of nodes associated with the environment"
  type = object({
    min_node_count               = optional(string)
    max_node_count               = optional(string)
    current_aggregate_node_count = optional(string)
  })
  default = {}
}

variable "type" {
  description = "Types that can be selected for an Environment. Valid values are: 'ENVIRONMENT_TYPE_UNSPECIFIED', 'BASE', 'INTERMEDIATE', 'COMPREHENSIVE'"
  type        = string
  default     = null
}

variable "forward_proxy_uri" {
  description = "URI of the forward proxy to be applied to the runtime instances in this environment. Must be in the format of {scheme}://{hostname}:{port}"
  type        = string
  default     = ""
}

# variable "properties" {
#   description = "Key-value pairs that may be used for customizing the environment"
#   type        = map(string)
#   default     = {}
# }

variable "analytics_enabled" {
  description = "Flag to enable/disable Analytics"
  type        = bool
  default     = false
}
