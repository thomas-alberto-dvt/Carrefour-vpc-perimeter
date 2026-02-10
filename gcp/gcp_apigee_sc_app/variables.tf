# Common app variables section
variable "name" {
  description = "The name of the app"
  type        = string
}

variable "callback_url" {
  description = "The callback URL of the app used in OAuth 2.0 authorization code flows"
  type        = string
  default     = ""
}

variable "attributes" {
  description = "Keys and values to be stored as custom attributes of the app"
  type        = map(string)
  default     = {}
}

# Company variables section
variable "company_name" {
  description = "The name of a company"
  type        = string
  default     = ""
}

# Developer variables section
variable "developer_email" {
  description = "The email address of developer"
  type        = string
  default     = ""
}

# App Credential variables section
variable "consumer_key" {
  description = "The key of credential"
  type        = string
  default     = ""
}

variable "consumer_secret" {
  description = "The secret of credential"
  type        = string
  default     = ""
}

variable "api_products" {
  description = "The API products to associate this credential with"
  type        = list(string)
  default     = []
}

variable "scopes" {
  description = "The scopes to allow this credential to be used with"
  type        = list(string)
  default     = []
}

variable "credential_attributes" {
  description = "Keys and values to be stored as custom attributes of the credential"
  type        = map(string)
  default     = {}
}
