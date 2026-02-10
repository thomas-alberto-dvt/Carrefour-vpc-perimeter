##########################################################
###   BASICS
##########################################################

variable "name"{
    type = string
    description = "Cluster name"
}

variable "location"{
    type = string
    description = "The region of the GKE Cluster"
}

variable "node_locations"{
    type = list(string)
    description = "Node Locations"
    default = null
}

variable "deletion_protection"{
    type = bool
    default = true
    description = "Deletion Protection"
}

variable "identity_service_config" {
  type = bool
  description = "Whether to enable the Identity Service component"
  default = false
}


variable "cluster_ipv4_cidr"{
    type = string
    description = "IPV4 CIDR"
    default = ""
}

variable "cluster_autoscaling" {
  type = any
  description = "Per-cluster configuration of Node Auto-Provisioning with Cluster Autoscaler to automatically adjust the size of the cluster and create/delete node pools based on the current needs of the cluster's workload"
  default = {}
#   type = object({
#     enabled = bool
#     autoscaling_profile = string
#   })
}

variable "binary_authorization" {
  type = any
  description = "Configuration options for the Binary Authorization feature"
  default = {}
  # type = object({
  #   evaluation_mode = string # "DISABLED" or "PROJECT_SINGLETON_POLICY_ENFORCE"
  # })
}

variable "service_external_ips_config" {
  type = bool
  description = "Configuration options for the Binary Authorization feature"
  default = true
}

# variable "mesh_certificates" {
#   type = any
#   description = "Enable Mesh certificates"
#   default = {}
  # type = object({
  #   enable_certificates = bool
  # })
# }

# variable "workload_pool" {
#   type = string
#   description = "The workload pool to attach all Kubernetes service accounts to"
#   default = ""
# }

variable "database_encryption" {
  type = any
  description = "Database Encryption"
  default = {}
#   type = object({
#     state = string
#     key_name = string
#   })
}

variable "description" {
  type = string
  description = "Cluster Description"
  default = ""
}

variable "default_max_pods_per_node" {
  type = number
  description = "Default max pods per node"
  default = 110
}

variable "enable_shielded_nodes" {
  type = bool
  description = "Enable Shielded Nodes features on all nodes in this cluster"
  default = true
}

variable "initial_node_count" {
  type = number
  description = "Initial Node count"
  default = 1
}

variable "ip_allocation_policy" {
  type = any
  description = "Configuration of cluster IP allocation for VPC-native clusters"
  default = {}
  # type = object({
  #   cluster_secondary_range_name = string
  #   services_secondary_range_name = string
  #   cluster_ipv4_cidr_block = string
  #   services_ipv4_cidr_block = string
  #   stack_type = string
  #   additional_pod_ranges_config = string
  # })
}

variable "networking_mode"{
    type = string
    description = "Networking mode"
    default = "VPC_NATIVE"
}

variable "logging_config" {
  type = any
  description = "Configuration of cluster IP allocation for VPC-native clusters"
  default = {}
  # type = object({
  #   enable_components = tuple([ string ])
  # })
}

variable "logging_service" {
  type = string
  description = "Logging Config"
  default = ""
}

variable "maintenance_policy" {
  type = any
  description = " The maintenance policy to use for the cluster"
  default = {}
  # type = object({
  #   daily_maintenance_window = object({
  #     start_time = string
  #   })
  #   recurring_window = object({
  #     start_time = string
  #     end_time = string
  #     recurrence = string
  #   })
  #   maintenance_exclusion = object({
  #     exclusion_name = string
  #     start_time = string
  #     end_time = string
  #     exclusion_options = object({
  #       scope = string
  #     })
  #   })
  # })
}

variable "master_authorized_networks_config" {
  type = any
  description = "The desired configuration options for master authorized networks"
  default = {}
  # type = object({
  #   cidr_blocks = object({
  #     cidr_block = string
  #     display_name = string
  #   })
  #   gcp_public_cidrs_access_enabled = bool
  # })
}

variable "min_master_version"{
    type = string
    description = "The minimum version of the master. GKE will auto-update the master to new versions, so this does not guarantee the current master version--use the read-only master_version field to obtain that."
}

variable "monitoring_config" {
  type = any
  description = "Monitoring configuration for the cluster"
  default = {}
  # type = object({
  #   enable_components = tuple([ string ])
  #   managed_prometheus = object({
  #     enabled = bool
  #   })
  #   advanced_datapath_observability_config = object({
  #     enable_metrics = bool
  #     relay_mode = string
  #   })
  # })
}

variable "monitoring_service" {
  type = string
  description = "The monitoring service that the cluster should write metrics to."
  default = ""
}

variable "network_policy" {
  type = any
  description = "Configuration options for the NetworkPolicy feature"
  default = {}
  # type = object({
  #   enable = bool
  #   provider = string
  # })
}

variable "notification_config" {
  type = any
  description = "Configuration for the cluster upgrade notifications"
  default = {}
  # type = object({
  #   pubsub = object({
  #     enabled = bool
  #     topic = string
  #     filter = object({
  #       event_type = string
  #     })
  #   })
  # })
}

variable "confidential_nodes" {
  type = bool
  description = "Configuration for Confidential Nodes feature"
  default = false
  # type = object({
  #   enabled = bool
  # })
}

variable "authenticator_groups_config" {
  type = any
  description = "The name of the RBAC security group for use with Google security groups in Kubernetes RBAC"
  default = {}
  # type = object({
  #   security_group = string
  # })
}

variable "private_cluster_config" {
  type = any
  description = "Configuration for private clusters, clusters with private nodes"
  default = {}
  # type = object({
  #   enable_private_nodes = bool
  #   enable_private_endpoint = bool
  #   master_ipv4_cidr_block = string
  #   master_global_access_config = object({
  #     enabled = bool
  #   })
  # })
}

variable "release_channel" {
  type = any
  description = "Realease Channel"
  default = {}
  # type = object({
  #   channel = string
  # })
}

variable "remove_default_node_pool" {
  type = bool
  description = "Remove default node pool"
  default = true
}

variable "resource_labels" {
  type        = map(string)
  description = "The GCP labels to attach on the GKE cluster"
  default     = {}
}
variable "cost_management_config" {
  type = any
  description = "Whether to enable network egress metering for this cluster"
  default = {}
  # type = object({
  #   enabled = bool
  # })
}

variable "subnetwork"{
    type = string
    description = "Subetwork name"
}

variable "vertical_pod_autoscaling" {
  type = any
  description = "Vertical Pod Autoscaling automatically adjusts the resources of pods controlled by it"
  default = {}
  # type = object({
  #   enabled = bool
  # })
}

variable "workload_identity_config" {
  type = any
  description = "Workload Identity allows Kubernetes service accounts to act as a user-managed Google IAM Service Account"
  default = {}
  # type = object({
  #   enabled = bool
  # })
}

variable "enable_intranode_visibility" {
  type = bool
  description = "This makes same node pod to pod trafficfalse visible for VPC network."
  default = false
}

variable "datapath_provider" {
  type = string
  description = "The desired datapath provider for this cluster. FORCES REPLACEMENT"
  default = "DATAPATH_PROVIDER_UNSPECIFIED"
}

variable "dns_config" {
  type = any
  description = "Configuration for Using Cloud DNS for GKE"
  default = {}
  # type = object({
  #   cluster_dns = string
  #   cluster_dns_scope = string
  #   cluster_dns_domain = string
  # })
}

##########################################################
###   Addons
##########################################################

variable "addons_config" {
  type = any
  description = "The configuration for addons supported by GKE."
  default = {}

#   type = object({
#     http_load_balancing = bool
#     horizontal_pod_autoscaling bool
#     network_policy_config = bool
#     gcp_filestore_csi_driver_config = bool
#     gcs_fuse_csi_driver_config = bool
#     cloudrun_config = object({
#       disabled = bool
#       load_balancer_type = string
#     })
#     dns_cache_config = bool
#     gce_persistent_disk_csi_driver_config = bool
#     gke_backup_agent_config = bool
#     config_connector_config = bool
#   })
}

##########################################################
###   Networking
##########################################################

variable "network"{
    type = string
    description = "Network name"
}


