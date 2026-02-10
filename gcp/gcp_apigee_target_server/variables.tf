variable "env_id" {
  description = "Apigee environment ID in the format 'organizations/{{org_name}}/environments/{{env_name}}'"
  type        = string
}

variable "name" {
  description = "Name of the target server"
  type        = string
}

variable "description" {
  description = "Description of the target server"
  type        = string
  default     = ""
}

variable "host" {
  description = "FQDN name of the target server"
  type        = string
}

variable "port" {
  description = "Port number of the target server"
  type        = number
  default     = 443
}

variable "protocol" {
  description = "Protocol of connection to the target server"
  type        = string
  default     = "HTTP"
}

variable "is_enabled" {
  description = "This flag enable and disable the target server"
  type        = bool
  default     = true
}

variable "s_sl_info" {
  description = "Specifies TLS configuration info for this TargetServer"
  type = object({
    enabled                  = optional(bool, false)
    client_auth_enabled      = optional(bool, false)
    key_store                = optional(string)
    key_alias                = optional(string)
    trust_store              = optional(string)
    ignore_validation_errors = optional(bool)
    protocols                = optional(list(string), [])
    ciphers                  = optional(list(string), [])
    common_name = optional(object({
      value          = string
      wildcard_match = bool
    }))
  })
  default = {}
}
