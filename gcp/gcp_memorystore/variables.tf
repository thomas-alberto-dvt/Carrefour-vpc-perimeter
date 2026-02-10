#Official Doc: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/redis_instance#argument-reference

##########################################
# Required environment variables section #
##########################################
variable "project" {
  description = "GCP project name"
  type        = string
}

variable "region" {
  description = "The region in which the resource belongs to."
  type        = string
}

#######################################
# Required resource variables section #
#######################################

variable "name" {
  description = "The name of the instance."
  type        = string
}

variable "memory_size" {
  description = "Redis memory size in GiB."
  type        = number
  default   = 1
}

#######################################
# Optional resource variables section #
#######################################

variable "alternative_location_id" {
  description = "Only applicable to STANDARD_HA tier which protects the instance against zonal failures by provisioning it across two zones. If provided, it must be a different zone from the one provided in locationId."
  type        = string
  default     = null
}

variable "auth_enabled" {
  description = "Indicates whether OSS Redis AUTH is enabled for the instance. "
  type        = bool
  default     = false
}

variable "authorized_network" {
  description = "The full name of the Google Compute Engine network to which the instance is connected. If left unspecified, the default network will be used."
  type        = string
  default     = null
}

variable "connect_mode" {
  description = " The connection mode of the Redis instance."
  type        = string
  default     = "DIRECT_PEERING"
}

variable "display_name" {
  description = "An arbitrary and optional user-provided name for the instance."
  type        = string
  default     = null
}

variable "labels" {
  description = "Resource labels to represent user provided metadata."
  type        = map(string)
  default     = {}
}

variable "redis_configs" {
  description = "Redis configuration parameters, according to http://redis.io/topics/config"
  type        = map(string)
  default     = {}
}

variable "location_id" {
  description = " The zone where the instance will be provisioned. If not provided, the service will choose a zone for the instance. For STANDARD_HA tier, instances will be created across two zones for protection against zonal failures."
  type        = string
  default     = null
}

variable "persistence_config" { 
  description = "Persistence configuration for an instance"
  type        = any
  default     = {}

  # example of used fields

  #object({
  #  persistence_mode        = string
  #  rdb_snapshot_period     = string
  #  rdb_snapshot_start_time = string
  #})
}

variable "delete_snapshots" {
  description = "Variable for deleting all previous snapshots"
  type        = bool
  default     = false
}

variable "maintenance_policy" { 
  description = "Maintenance policy for an instance."
  type        = any
  default     = {}

  # example of used fields

  # object({
  #  description               = string
  #  weekly_maintenance_window = object({
  #    day        = string
  #    start_time = object({
  #      hours    = number
  #      minutes  = number
  #      seconds  = number
  #      nanos    = number
  #    })
  #  })
  #})
}

variable "redis_version" {
  description = "The version of Redis software. If not provided, latest supported version will be used. "
  type        = string
  default     = null
}

variable "reserved_ip_range" {
  description = "The CIDR range of internal addresses that are reserved for this instance. If not provided, the service will choose an unused /29 block"
  type        = string
  default     = null
}

variable "tier" {
  description = "The service tier of the instance. "
  type        = string
  default     = "BASIC"
}

variable "transit_encryption_mode" {
  description = "The TLS mode of the Redis instance, If not provided, TLS is disabled for the instance."
  type        = string
  default     = "DISABLED"
}

variable "replica_count" {
  description = "The number of replica nodes"
  type        = number
  default     = 0
}

variable "read_replicas_mode" {
  description = "Read replica mode. Can only be specified when trying to create the instance."
  type        = string
  default     = "READ_REPLICAS_DISABLED"
}

variable "secondary_ip_range" {
  description = "Additional IP range for node placement. Required when enabling read replicas on an existing instance"
  type        = string
  default     = null
}

variable "customer_managed_key" {
  description = "The KMS key reference that you want to use to encrypt the data at rest for this Redis instance."
  type        = string
  default     = null
}
