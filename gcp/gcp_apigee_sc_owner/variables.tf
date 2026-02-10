# Company variables section
variable "company_name" {
  description = "The name of company"
  type        = string
  default     = ""
}

variable "display_name" {
  description = "The display name of company"
  type        = string
  default     = ""
}

variable "role_name" {
  description = "The name of a role"
  type        = string
  default     = ""
}

# Developer variables section
variable "email" {
  description = "The email address of developer"
  type        = string
  default     = ""
}

variable "first_name" {
  description = "The first name of developer"
  type        = string
  default     = ""
}

variable "last_name" {
  description = "The last name of developer"
  type        = string
  default     = ""
}

variable "user_name" {
  description = "The user name of developer"
  type        = string
  default     = ""
}

# Common variables section
variable "attributes" {
  description = "Keys and values to be stored as custom attributes of the owner"
  type        = map(string)
  default     = {}
}
