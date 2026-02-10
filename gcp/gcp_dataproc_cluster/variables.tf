#######################################
# Required resource variables section #
#######################################

variable "project" {
  description = "GCP project name"
  type        = string
}

variable "region" {
  description = "GCP Region to deploy the cloud run service"
  type        = string
}

variable "name" {
  description = "The ID of the instance or a fully qualified identifier for the instance"
  type        = string
}

##############################
# Optional variables section #
##############################
variable "labels" {
  description = "A set of key/value label pairs to assign to the created resources"
  type        = map(string)
  default     = {}
}

variable "graceful_decommission_timeout" {
  description = "Allows graceful decomissioning"
  type        = number
  default     = -1
}

variable "staging_bucket" {
  description = "The Cloud Storage staging bucket used to stage files, such as Hadoop jars, between client machines and the cluster"
  type        = string
  default     = ""
}

variable "gke_cluster" {
  description = "Set to true if you want deploy a virtual Dataproc on GKE cluster"
  type        = bool
  default     = false
}

variable "dataproc_metastore_service" {
  description = "Resource name of an existing Dataproc Metastore service"
  type        = string
  default     = ""
}

##########################################
# Optional GCE cluster variables section #
##########################################
variable "temp_bucket" {
  description = "The Cloud Storage temp bucket used to store ephemeral cluster and jobs data, such as Spark and MapReduce history files"
  type        = string
  default     = ""
}

variable "network" {
  description = "The name or self_link of the Google Compute Engine network to the cluster will be part of"
  type        = string
  default     = ""
}

variable "subnetwork" {
  description = "The name or self_link of the Google Compute Engine subnetwork the cluster will be part of"
  type        = string
  default     = ""
}

variable "gce_cluster_config" {
  description = "Common config settings for resources of Google Compute Engine cluster instances, applicable to all instances in the cluster"
  type        = any
  default     = {}

  # default = object({
  #   zone                   = string       # optional
  #   service_account        = string       # optional
  #   service_account_scopes = list(string) # optional, default []
  #   tags                   = list(string) # optional, default []
  #   internal_ip_only       = bool         # optional, default true
  #   metadata               = map(string)  # optional, default {}
  #   node_group_uri         = string       # optional
  #   reservation_affinity = object({
  #     consume_reservation_type = string # optional
  #     key                      = string # optional
  #     values                   = string # optional
  #   })
  #   shielded_instance_config = object({
  #     enable_secure_boot          = bool # optional, default false
  #     enable_vtpm                 = bool # optional, default false
  #     enable_integrity_monitoring = bool # optional, default false
  #   })
  # })
}

variable "master_config" {
  description = "Object that defines the master nodes configuration"
  type        = any
  default     = {}

  # default = object({
  #   num_instances     = number # optional, default 1
  #   machine_type      = string # optional
  #   min_cpu_platform  = string # optional
  #   image_uri         = string # optional
  #   boot_disk_type    = string # optional, default pd-standard
  #   boot_disk_size_gb = number # optional, default 500
  #   num_local_ssds    = number # optional, default 0
  #   accelerators = list(object({
  #     accelerator_type  = string # required
  #     accelerator_count = number # required
  #   }))
  # })
}

variable "worker_config" {
  description = "The Google Compute Engine config settings for the master/worker instances in a cluster"
  type        = any
  default     = {}

  # default = object({
  #   num_instances     = number # optional, default 1
  #   machine_type      = string # optional
  #   min_cpu_platform  = string # optional
  #   image_uri         = string # optional
  #   boot_disk_type    = string # optional, default pd-standard
  #   boot_disk_size_gb = number # optional, default 500
  #   num_local_ssds    = number # optional, default 0
  #   accelerators = list(object({
  #     accelerator_type  = string # required
  #     accelerator_count = number # required
  #   }))
  # })
}

variable "preemptible_worker_config" {
  description = "The Google Compute Engine config settings for the additional (aka preemptible) instances in a cluster"
  type        = any
  default     = {}

  # default = object({
  #   preemptibility    = string # optional, default PREEMTIBLE
  #   num_instances     = number # optional, default 0
  #   boot_disk_type    = string # optional, default pd-standard
  #   boot_disk_size_gb = number # optional, default 500
  #   num_local_ssds    = number # optional, default 0
  # })
}

variable "software_config" {
  description = "value"
  type        = any
  default     = {}

  # default = object({
  #   image_version       = string       # optional
  #   override_properties = map(string)  # optional, default {}
  #   optional_components = list(string) # optional, default []
  # })
}

variable "kerberos_config" {
  description = "Kerberos related configuration"
  type        = any
  default     = {}

  # default = object({
  #   cross_realm_trust_admin_server        = string # optional
  #   cross_realm_trust_kdc                 = string # optional
  #   cross_realm_trust_realm               = string # optional
  #   cross_realm_trust_shared_password_uri = string # optional
  #   enable_kerberos                       = bool # optional
  #   kdc_db_key_uri                        = string # optional
  #   key_password_uri                      = string # optional
  #   keystore_uri                          = string # optional
  #   keystore_password_uri                 = string # optional
  #   kms_key_uri                           = string # optional
  #   realm                                 = string # optional
  #   root_principal_password_uri           = string # optional
  #   tgt_lifetime_hours                    = number # optional
  #   truststore_password_uri               = string # optional
  #   truststore_uri                        = string # optional
  # })
}

variable "autoscaling_policy" {
  description = "The autoscaling policy config associated with the cluster."
  type        = string
  default     = ""
}

variable "initialization_action" {
  description = "value"
  type        = any
  default     = []

  # default = list(object({
  #   script      = string # optional
  #   timeout_sec = number # optional, default 300
  # }))
}

variable "kms_key_name" {
  description = "The Cloud KMS key name to use for PD disk encryption for all instances in the cluster"
  type        = string
  default     = ""
}

variable "lifecycle_config" {
  description = "value"
  type        = any
  default     = {}

  # default = object({
  #   idle_delete_ttl  = string # optional
  #   auto_delete_time = string # optional    
  # })
}

variable "enable_http_port_access" {
  description = "The flag to enable http access to specific ports on the cluster from external sources (aka Component Gateway)"
  type        = bool
  default     = false
}

variable "dataproc_metric_config" {
  description = "The config for Dataproc metrics"
  type        = any
  default     = {}

  # default = object({
  #   metric_source    = string # optional
  #   metric_overrides = string # optional    
  # })
}

##########################################
# Optional GKE cluster variables section #
##########################################
variable "dataproc_cluster" {
  description = "Resource name of an existing Dataproc Cluster to act as a Spark History Server for the workload"
  type        = string
  default     = ""
}

variable "kubernetes_namespace" {
  description = "A namespace within the Kubernetes cluster to deploy into"
  type        = string
  default     = ""
}

variable "kubernetes_software_config" {
  description = "The software configuration for this Dataproc cluster running on Kubernetes"
  type        = any
  default     = {}

  # default = object({
  #   component_version = map(string) # required
  #   properties        = map(string) # required
  # })
}

variable "gke_cluster_target" {
  description = "A target GKE cluster to deploy to. It must be in the same project and region as the Dataproc cluster"
  type        = string
  default     = ""
}

variable "node_pool_target" {
  description = "value"
  type        = any
  default     = []

  # default = list(object({
  #   node_pool_target = string       # required
  #   node_pool_roles  = list(string) # required
  # 
  #   locations = list(string) # required
  # 
  #   min_node_count = string # optional
  #   max_node_count = string # optional
  # 
  #   machine_type     = string # optional
  #   local_ssd_count  = number # optional
  #   preemptible      = string # optional
  #   min_cpu_platform = string # optional
  #   spot             = bool   # optional
  # }))
}
