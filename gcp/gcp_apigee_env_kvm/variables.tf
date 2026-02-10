variable "env_id" {
  description = "Apigee environment ID in the format 'organizations/{{org_name}}/environments/{{env_name}}'"
  type        = string
}

variable "name" {
  description = "Name of the key value map"
  type        = string

  validation {
    condition     = strcontains(var.name, "/") == false
    error_message = "The KVM name can not include the '/' char"
  }
}

variable "key_value_map" {
  description = "The key value map values to create"
  type        = any
  default     = {}
}
