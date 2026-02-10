variable "name" {
  description = "The ID of the shared flow"
  type        = string
}

variable "org_id" {
  description = " The Apigee Organization name associated with the Apigee instance."
  type = string
}

variable "config_bundle" {
  description = "Path to the config zip bundle"
  type        = string
  default     = ""
}

variable "deployments" {
  description = "Map of objects that definds a shared flow deployment"
  type = map(object({ # the key should be de environment name
    revision        = optional(number, 0)
    service_account = optional(string, null)
  }))
  default = {}
}

