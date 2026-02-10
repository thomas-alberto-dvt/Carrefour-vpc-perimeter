##########################################
# Required environment variables section #
##########################################

variable "project" {
  description = "GCP project name"
  type        = string
}

variable "name" {
  description = "Name of the topic"
  type        = string
}

variable "kms_key_name" {
  description = "The resource name of the Cloud KMS CryptoKey to be used to protect access to messages published on this topic"
  type        = string
  default     = ""
}

variable "labels" {
  description = "A set of key/value label pairs to assign to this Topic"
  type        = map(string)
  default     = {}
}

variable "message_retention_duration" {
  description = "Indicates the minimum duration to retain a message after it is published to the topic, in seconds, min 600, max 2678400"
  type        = number
  default     = 0
}

variable "allowed_persistence_regions" {
  description = "A list of IDs of GCP regions where messages that are published to the topic may be persisted in storage"
  type        = list(string)
  default     = []
}

variable "schema_type" {
  description = "The type of the schema definition"
  type        = string
  default     = "TYPE_UNSPECIFIED"
}

variable "schema_encoding" {
  description = "The type of the schema definition"
  type        = string
  default     = "ENCODING_UNSPECIFIED"
}

variable "schema_definition" {
  description = "The definition of the schema. This should contain a string representing the full definition of the schema that is a valid schema definition of the type specified in type"
  type        = string
  default     = ""
}
