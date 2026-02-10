variable "project" {
  description = "GCP project name"
  type        = string
}

variable "name" {
  description = "Name of the subscription"
  type        = string
}

variable "topic" {
  description = "A reference to a Topic resource, of the form projects/{project}/topics/{{name}}"
  type        = string
}

variable "labels" {
  description = "A set of key/value label pairs to assign to this Subscription"
  type        = map(string)
  default     = {}
}

variable "ack_deadline_seconds" {
  description = "Maximum time in seconds after a subscriber receives a message before the subscriber should acknowledge the message"
  type        = number
  default     = 0
}

variable "message_retention_duration" {
  description = "How long in seconds to retain unacknowledged messages in the subscription's backlog, from the moment a message is published"
  type        = number
  default     = 0
}

variable "retain_acked_messages" {
  description = "Indicates whether to retain acknowledged messages"
  type        = bool
  default     = false
}

variable "filter" {
  description = "The subscription only delivers the messages that match the filter"
  type        = string
  default     = ""
}

variable "enable_message_ordering" {
  description = "If true, messages published with the same orderingKey in PubsubMessage will be delivered to the subscribers in the order in which they are received by the Pub/Sub system"
  type        = bool
  default     = false
}

variable "enable_exactly_once_delivery" {
  description = "If true, Pub/Sub provides the following guarantees for the delivery of a message with a given value of messageId on this Subscriptions"
  type        = bool
  default     = false
}

variable "expiration_policy_ttl" {
  description = "Specifies the 'time-to-liv' duration in seconds for an associated resource. 0 implies no expiration"
  type        = number
  default     = 0
}

variable "bigquery_config" {
  description = "If delivery to BigQuery is used with this subscription, this field is used to configure it"
  type        = any
  default     = {}

  # object definition

  # default = object({
  #   table                 = string # required
  #   use_topic_schema      = bool   # optional, default false
  #   use_table_schema      = bool   # optional, default false
  #   write_metadata        = bool   # optional, default false
  #   drop_unknown_fields   = bool   # optional, default false
  #   service_account_email = string # optional, default false
  # })
}

variable "cloud_storage_config" {
  description = "If delivery to Cloud Storage is used with this subscription, this field is used to configure it"
  type        = any
  default     = {}

  # object definition

  # default = object({
  #   bucket          = string # required
  #   filename_prefix = string # optional, default ""
  #   filename_suffix = string # optional, default ""
  #   max_duration    = number # optional, default -1
  #   max_bytes       = number # optional, default 0
  #   write_metadata  = bool   # optional, default false
  # })
}

variable "push_config" {
  description = "If push delivery is used with this subscription, this field is used to configure it"
  type        = any
  default     = {}

  # object definition

  # default = object({
  #   push_endpoint         = string      # required
  #   attributes            = map(string) # optional, default {}
  #   write_metadata        = string      # optional, default ""
  #   service_account_email = string      # required if oidc token will be provided, default ""
  #   audience              = string      # optional, default ""
  # })
}

variable "dead_letter_policy" {
  description = "A policy that specifies the conditions for dead lettering messages in this subscription"
  type        = any
  default     = {}

  # object definition

  # default = object({
  #   dead_letter_topic     = string # optional, default ""
  #   max_delivery_attempts = string # optional, default ""
  # })
}

variable "retry_policy" {
  description = "A policy that specifies how Pub/Sub retries message delivery for this subscription"
  type        = any
  default     = {}

  # object definition

  # default = object({
  #   minimum_backoff = number # optional, default 0
  #   maximum_backoff = number # optional, default 0 # 
  # })
}
