variable "name" {
  description = "The name of the proxy"
  type        = string
}

variable "bundle" {
  description = "The filename of the bundle zip"
  type        = string
  default     = ""
}

variable "bundle_hash" {
  description = "The hash of the bundle zip used to detect changes of the contents of the zip"
  type        = string
  default     = ""
}

variable "deployments" {
  description = "Map of objects that definds a proxy deployment"
  type = map(object({ # the key should be de environment name
    revision        = optional(number, 0)
    delay           = optional(number, 0)
    service_account = optional(string, null)
  }))
  default = {}
}

variable "kvm" {
  description = "Object that defines a proxy kvm"
  type = object({
    name      = optional(string, "")
    encrypted = optional(bool, false)
    entries   = optional(map(string), {})
  })
  default = {}
}

variable "policies" {
  description = "Map of objects that represents a proxy policy definition"
  type = map(object({
    name     = optional(string, "")
    revision = optional(number, 0)
    file     = optional(string, "")
  }))
  default = {}
}
