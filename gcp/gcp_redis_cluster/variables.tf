#Official Doc: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/redis_cluster#argument-reference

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

variable "shard_count" {
  description = "Number of shards for the Redis cluster."
  type        = string
}

variable "network" {
  description = "The consumer network where the network address of the discovery endpoint will be reserved, in the form of projects/{network_project_id_or_number}/global/networks/{network_id}."
  type        = string
}


#######################################
# Optional resource variables section #
#######################################

variable "authorization_mode" {
  description = "The authorization mode of the Redis cluster. If not provided, auth feature is disabled for the cluster. Default value is AUTH_MODE_DISABLED. Possible values are: AUTH_MODE_UNSPECIFIED, AUTH_MODE_IAM_AUTH, AUTH_MODE_DISABLED."
  type        = string
  default     = "AUTH_MODE_DISABLED"
}

variable "transit_encryption_mode" {
  description = "The in-transit encryption for the Redis cluster. If not provided, encryption is disabled for the cluster. Default value is TRANSIT_ENCRYPTION_MODE_DISABLED. Possible values are: TRANSIT_ENCRYPTION_MODE_UNSPECIFIED, TRANSIT_ENCRYPTION_MODE_DISABLED, TRANSIT_ENCRYPTION_MODE_SERVER_AUTHENTICATION"
  type        = string
  default     = "TRANSIT_ENCRYPTION_MODE_DISABLED"
}

variable "replica_count" {
  description = "The number of replica nodes per shard"
  type        = number
  default     = 0
}

variable "deletion_protection_enabled" {
  description = "Indicates if the cluster is deletion protected or not. If the value if set to true, any delete cluster operation will fail."
  type = bool
  default = true
}
