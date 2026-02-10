#Official Doc: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/filestore_instance#argument-reference

##########################################
# Required environment variables section #
##########################################
variable "project" {
  description = "GCP project name"
  type        = string
}

#######################################
# Required resource variables section #
#######################################

variable "name" {
  description = "The name of the instance."
  type        = string
}

variable "tier" {
  description = "The service tier of the instance. Possible values include: BASIC_HDD, BASIC_SSD, ZONAL and ENTERPRISE."
  type        = string
  default     = "BASIC_HDD"
}

variable "file_shares" {
  description = "File system shares on the instance. For this version, only a single file share is supported."
  type        = any
  
  # example of used fields

  #object({
  #  name               = string
  #  capacity_gb        = number
  #  source_backup      = string
  #  nfs_export_options = object({
  #    ip_ranges   = list(string)
  #    access_mode = string
  #    squash_mode = string
  #    anon_uid    = number
  #    anon_gid    = number
  #  )}
  #})
}

variable "networks" {
  description = "VPC networks to which the instance is connected. For this version, only a single network is supported."
  type        = any
  
  # example of used fields

  #object({
  #  network           = string
  #  modes             = list(string)
  #  reserved_ip_range = string
  #  connect_mode      = string
  #})
}

#######################################
# Optional resource variables section #
#######################################

variable "description" {
  description = "A description of the instance."
  type        = string
  default     = null
}

variable "protocol" {
  description = "NFS version dor file sharing protocol, either NFSv3 or NFSv4.1. NFSv4.1 can be used with HIGH_SCALE_SSD, ZONAL, REGIONAL and ENTERPRISE."
  type        = string
  default     = "NFS_V3"
}

variable "labels" {
  description = "Resource labels to represent user provided metadata."
  type        = map(string)
  default     = {}
}

variable "kms_key_name" {
  description = "KMS key name used for data encryption"
  type        = string
  default     = null
}

variable "deletion_protection_enabled" {
  description = "Indicates whether the instance is protected against deletion."
  type        = bool
  default     = true
}

variable "deletion_protection_reason" {
  description = "The reason for enabling deletion protection"
  type        = string
  default     = ""
}

variable "performance_config" {
  description = "Performance configuration for the instance. If not provided, the default performance settings will be used"
  type        = map(any)
  default     = {}
}

variable "location" {
  description = "The name of the location of the instance. This can be a region for ENTERPRISE tier instances."
  type        = string
  default     = ""
}
