variable "project" {
  description = "value"
  type        = string
}

variable "region" {
  description = "The region the instance will sit in"
  type        = string
}

variable "name" {
  description = "The name of the instance"
  type        = string
}

variable "database_version" {
  description = "value"
  type        = string
}

variable "maintenance_version" {
  description = "The current software version on the instance"
  type        = string
  default     = ""
}

variable "master_instance_name" {
  description = "The name of the existing instance that will act as the master in the replication setup"
  type        = string
  default     = ""
}

# variable "root_password" {
#   description = "Initial root password"
#   type        = string
#   default     = ""
# }

variable "encryption_key_name" {
  description = "The full path to the encryption key used for the CMEK disk encryption"
  type        = string
  default     = ""
}

variable "deletion_protection" {
  description = "Whether or not to allow Terraform to destroy the instance"
  type        = bool
  default     = true
}

variable "tier" {
  # https://cloud.google.com/sql/docs/admin-api/v1beta4/tiers
  description = "The machine type to use"
  type        = string
  default     = ""
}

variable "edition" {
  description = "The edition of the instance, valid values are ENTERPRISE or ENTERPRISE_PLUS"
  type        = string
  default     = "ENTERPRISE"
}

variable "labels" {
  description = "A set of key/value user label pairs to assign to the instance"
  type        = map(string)
  default     = {}
}

variable "activation_policy" {
  description = "This specifies when the instance should be active, valid values are ALWAYS, NEVER or ON_DEMAND"
  type        = string
  default     = "ALWAYS"
}

variable "availability_type" {
  description = "The availability type of the Cloud SQL instance, valid values are REGIONAL or ZONAL"
  type        = string
  default     = "ZONAL"
}

variable "collation" {
  description = "The name of server instance collation"
  type        = string
  default     = ""
}

variable "connector_enforcement" {
  description = "Specifies if connections must use Cloud SQL connectors, valid values are NOT_REQUIRED or REQUIRED"
  type        = string
  default     = "NOT_REQUIRED"
}

variable "deletion_protection_enabled" {
  description = "Enables deletion protection of an instance at the GCP level"
  type        = bool
  default     = true
}

variable "disk_autoresize" {
  description = "Enables auto-resizing of the storage size"
  type        = bool
  default     = false
}

variable "disk_autoresize_limit" {
  description = "The maximum size to which storage capacity can be automatically increased"
  type        = number
  default     = 0
}

variable "disk_size" {
  description = "The size of data disk, in GB. Size of a running instance cannot be reduced but can be increased"
  type        = number
  default     = 10
}

variable "disk_type" {
  description = "The type of data disk, valid values are PD_SSD or PD_HDD"
  type        = string
  default     = "PD_HDD"
}

variable "pricing_plan" {
  description = "Pricing plan for this instance, valid values are PER_USE"
  type        = string
  default     = "PER_USE"
}

variable "time_zone" {
  description = "The time_zone to be used by the database engine"
  type        = string
  default     = ""
}

variable "threads_per_core" {
  description = "value"
  type        = number
  default     = 0
}

variable "database_flags" {
  description = "A list of objects with the name and value for database flags"
  type        = any
  default     = []

  # example of used fields

  # type = list(object({
  #   name  = string # required
  #   value = string # required
  # }))
}

variable "ad_domain" {
  description = "The domain name for the active directory"
  type        = string
  default     = ""
}

variable "data_cache_enabled" {
  description = "Whether data cache is enabled for the instance"
  type        = bool
  default     = false
}

variable "deny_maintenance_period" {
  description = "Object that configures a deny maintenance period"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   end_date   = string # required, The date is in format yyyy-mm-dd
  #   start_date = string # required, The date is in format yyyy-mm-dd
  #   time       = string # required, The time is in format HH:mm:SS
  # })
}

variable "sql_server_audit_config" {
  description = "Object that configures a SQL Server Audit"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   bucket             = string # optional, bucket name
  #   upload_interval    = number # optional, value in seconds
  #   retention_interval = number # optional, value in seconds
  # })
}

variable "backup_configuration" {
  description = "Object that configures the backup"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   binary_log_enabled             = bool   # optional
  #   enabled                        = bool   # optional
  #   start_time                     = string # optional, The time is in format HH:MM
  #   point_in_time_recovery_enabled = bool   # optional
  #   location                       = string # optional
  #   transaction_log_retention_days = number # optional
  #   backup_retention_settings = object({
  #     retained_backups = number # optional
  #     retention_unit   = string # optional
  #   })
  # })
}

variable "ip_configuration" {
  description = "value"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   ipv4_enabled                                  = bool   # optional
  #   private_network                               = string # optional
  #   ssl_mode                                      = string # optional
  #   allocated_ip_range                            = string # optional
  #   enable_private_path_for_google_cloud_services = bool   # optional
  # })
}

variable "authorized_networks" {
  description = "List of authorized networks that can access the instance through the public IP"
  type        = any
  default     = []

  # example of used fields

  # type = list(object({
  #   expiration_time = string # optional
  #   name            = string # optional
  #   value           = string # required
  # }))
}

variable "psc_config" {
  description = "Object that configures the PSC connection access"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   psc_enabled               = bool         # optional
  #   allowed_consumer_projects = list(string) # optional
  # })
}

variable "location_preference" {
  description = "Object that configures the location preference"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   follow_gae_application = string # optional
  #   zone                   = string # optional
  #   secondary_zone         = string # optional
  # })
}

variable "maintenance_window" {
  description = "Object taht configures the maintenance window"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   day          = number # optional
  #   hour         = number # optional
  #   update_track = string # optional
  # })
}

variable "insights_config" {
  description = "Object that configures the insights options"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   query_insights_enabled  = bool   # optional
  #   query_string_length     = number # optional
  #   record_application_tags = bool   # optional
  #   record_client_address   = bool   # optional
  #   query_plans_per_minute  = number # optional
  # })
}

variable "password_validation_policy" {
  description = "Object that configures the password validation policy"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   min_length                  = number # optional
  #   complexity                  = string # optional
  #   reuse_interval              = number # optional
  #   disallow_username_substring = bool   # optional
  #   password_change_interval    = string # optional
  #   enable_password_policy      = bool   # optional
  # })
}

variable "replica_configuration" {
  description = "Object that configures the password validation policy"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   ca_certificate            = string       # optional
  #   client_certificate        = string       # optional
  #   client_key                = string       # optional
  #   connect_retry_interval    = number       # optional
  #   dump_file_path            = string       # optional
  #   failover_target           = bool         # optional
  #   master_heartbeat_period   = number       # optional
  #   password                  = string       # optional
  #   ssl_cipher                = string       # optional
  #   username                  = string       # optional
  #   verify_server_certificate = bool         # optional
  # })
}

variable "clone" {
  description = "Object that configures a cloned instance"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   source_instance_name = string       # optional
  #   point_in_time        = string       # optional
  #   preferred_zone       = string       # optional
  #   database_names       = list(string) # optional
  #   allocated_ip_range   = string       # optional
  # })
}

variable "restore_backup_context" {
  description = "Object thar configures"
  type        = any
  default     = {}

  # example of used fields

  # type = object({
  #   backup_run_id = number # optional
  #   instance_id   = string # optional
  #   project       = string # optional
  # })
}
