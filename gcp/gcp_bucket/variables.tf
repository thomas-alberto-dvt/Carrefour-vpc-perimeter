##########################################
# Required environment variables section #
##########################################

variable "project" {
  description = "GCP project name"
  type        = string
}

variable "env" {
  description = "Environment tag to resources"
  type        = string
}

#######################################
# Required resource variables section #
#######################################

variable "name" {
  description = "Bucket name"
  type        = string # Optional, required if tag is empty
  default     = ""
}

variable "tag" {
  description = "Bucket tag for build the name"
  type        = string # Optional, required if name is empty, pattern "tag-env-bucket"
  default     = ""
}

variable "region" {
  description = "The GCS region"
  type        = string
  default     = "europe-west1"
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the created resources"
  type        = map(any)
  default     = {}
}

#######################################
# Optional resource variables section #
#######################################

variable "force_destroy" {
  description = "If true, bucket deletion will destroy all objects inside"
  type        = bool
  default     = false
}

variable "storage_class" {
  description = "The Storage Class of the new bucket"
  type        = string
  default     = "STANDARD" # accepted values: STANDARD, MULTI_REGIONAL, REGIONAL, NEARLINE, COLDLINE, ARCHIVE
}

variable "default_event_based_hold" {
  description = "Whether or not to automatically apply an eventBasedHold to new objects added to the bucket"
  type        = bool
  default     = false
}

variable "uniform_bucket_level_access" {
  description = "Enables Uniform bucket-level access access to a bucket"
  type        = bool
  default     = true
}

variable "public_access_prevention" {
  description = "Prevents public access to a bucket"
  type        = string
  default     = "inherited" # accepted values: inherited, enforced
}

variable "versioning" {
  description = "While set to true, versioning is fully enabled for this bucket"
  type        = bool
  default     = false
}

variable "kms_key_name" {
  description = "The id of a Cloud KMS key that will be used to encrypt objects inserted into this bucket"
  type        = string
  default     = ""
}

variable "lifecycle_rules" {
  description = "List of lifecycle rules"
  type        = any
  default     = []

  # object definition

  # {
  #   action         = string # required, accepted values: Delete, SetStorageClass
  #   storage_class  = string # required if type is SetStorageClass, accepted values: STANDARD, MULTI_REGIONAL, REGIONAL, NEARLINE, COLDLINE, ARCHIVE

  #   condition      = object({
  #     age                        = number       # optional
  #     created_before             = string       # optional, A date (UTC) in the RFC 3339 format YYYY-MM-DD
  #     with_state                 = string       # optional, accepted values: LIVE, ARCHIVED, ANY
  #     matches_storage_class      = list(string) # optional, accepted values: STANDARD, MULTI_REGIONAL, REGIONAL, NEARLINE, COLDLINE, ARCHIVE, DURABLE_REDUCED_AVAILABILITY
  #     matches_prefix             = list(string) # optional
  #     matches_suffix             = list(string) # optional
  #     num_newer_versions         = number       # optional
  #     custom_time_before         = string       # optional, A date in the RFC 3339 format YYYY-MM-DD
  #     days_since_custom_time     = number       # optional, Days since the date set in the customTime metadata for the object      
  #     days_since_noncurrent_time = number       # optional
  #     noncurrent_time_before     = string       # optional, The date in RFC 3339 format YYYY-MM-DD when the object became nonconcurrent
  #   })
  # }
}

variable "website" {
  description = "Configuration if the bucket acts as a website. Supported attributes: main_page_suffix, not_found_page"
  type        = any
  default     = {}

  # object definition

  # {
  #   main_page_suffix = string # optional
  #   not_found_page   = string # optional
  # }
}

variable "retention_policy" {
  description = "Configuration of the bucket's data retention policy for how long objects in the bucket should be retained"
  type        = any
  default     = {}

  # object definition

  # {
  #   is_locked        = bool   # optional
  #   retention_period = number # optional if is_locked is true, in seconds
  # }  
}

variable "cors" {
  description = "The bucket's Cross-Origin Resource Sharing (CORS) configuration. Multiple blocks of this type are permitted"
  type        = any
  default     = []

  # object definition

  # {
  #   origin          = list(string) # optional
  #   method          = list(String) # optional, accepted values: GET, OPTIONS, POST, etc...
  #   response_header = list(string) # optional
  #   max_age_seconds = number       # optional
  # }
}

variable "logging" {
  description = "The bucket's Access & Storage Logs configuration"
  type        = any
  default     = {}

  # object definition

  # {
  #   log_bucket        = string # optional
  #   log_object_prefix = string # optional
  # }
}

#############################################
# Service Account optinal variables section #
#############################################

variable "service_accounts" {
  description = "List of service accounts to create/use"
  type        = any
  default     = {}

  # object definition

  # sa1 = {
  #   sa_tag   = string # Only for a generic name "sa_tag-bucket-env@example.com"
  #   sa_name  = string # Only for a desired name "sa_name@example.com"
  #   sa_email = string # Only for an existing service_account
  # }
}

variable "bindings" {
  description = "List of roles to grant between service accounts and buckets"
  type        = any
  default     = []

  # object definition

  # {
  #   sa_key         = string       # a key defined in service_accounts map
  #   sa_role        = string
  #   sa_permissions = list(string)
  # }
}

variable "groups" {
  description = "List of groups to use"
  type        = any
  default     = {}

  # object definition

  # group1 = {
  #   group_email = string
  # }
}

variable "group_bindings" {
  description = "List of roles to grant between groups and buckets"
  type        = any
  default     = []

  # object definition

  # {
  #   group_key         = string       # a key defined in groups map
  #   group_role        = string
  #   group_permissions = list(string)
  # }
}

variable "special_users" {
  description = "list of special users to use"
  type        = any
  default     = {}

  # object definition

  # special1 = {
  #   special = string
  # }
}

variable "special_bindings" {
  description = "List of roles to grant between special users and buckets"
  type        = any
  default     = []

  # object definition

  # {
  #   su_key         = string       # a key defined in special_users map
  #   su_role        = string
  #   su_permissions = list(string)
  # }
}
