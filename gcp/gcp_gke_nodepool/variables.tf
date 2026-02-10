variable "cluster"{ #Required
    type = string
    description = "Cluster ID"
}
variable "location"{ #Required
    type = string
    description = "The region of the GKE Cluster"
}
variable "autoscaling" { #Optional
  type = any
  description = "Configuration required by cluster autoscaler to adjust the size of the node pool to the current cluster usage"
  default = {}

  # example of used fields

  #type = object({
  #  min_node_count         = number #Obligatory
  #  max_node_count         = number #Obligatory
  #  location_policy        = string #Optional
  #})
}
variable "initial_node_count" { #Optional
  type = number
  description = "The initial number of nodes for the pool"
  default = 0
}

variable "management" { #Optional
  type = object({
   auto_repair        = bool
   auto_upgrade       = bool
  })
  description = "Node management configuration, wherein auto-repair and auto-upgrade is configured"
  default = {
    auto_repair = true
    auto_upgrade = false
  }
  # example of used fields
  
}

variable "max_pods_per_node" { #Optional
  type = number
  description = "Maximum number of pods per node in this node pool"
  default = 110
}

variable "node_locations"{ #Optional
  type = list(string)
  description = "Node Locations"
  default = []
}

variable "name" { #Required
  type = string
  description = "The name of the node pool"
}

variable "name_prefix" { #Optional
  type = string
  description = "Creates a unique name for the node pool beginning with the specified prefix"
  default = ""
}

variable "node_config" { #Optional
  type = any
  description = "Parameters used in creating the node pool"
  default = {}
  # example of used fields

#   type = object({
#     disk_size_gb          = number #Optional
#     disk_type             = string #Optional
#     image_type            = string #Optional
#     labels                = map(string) #Optional
#     local_ssd_count       = number #Optional
#     machine_type          = string #Optional
#     oauth_scopes          = tuple([ string ]) #Optional
#     preemtible            = bool #Optional
#     service_account       = string #Optional
#     linux_node_config = object({
#       cgroup_mode         = string #Optional
#     })
#     shielded_instance_config = object({
#       enable_secure_boot  = bool #Optional
#     })
#   })
}

variable "network_config" { #Optional
  type = any
  description = "Parameters used in creating the node pool"
  default = {}
  # example of used fields

  #object({
  # enable_private_nodes  = bool #Optional
  # pod_ipv4_cidr_block   = string #Optional
  # pod_range             = string  #Optional
  #})
}

variable "node_count" { #Optional
  type = number
  description = "The number of nodes per instance group."
  default = null
}

variable "project" { #Optional
  type = string
  description = "The ID of the project in which to create the node pool. If blank, the provider-configured project will be used."
  default = ""
}

variable "upgrade_settings" { #Optional
  type = any
  description = "Specify node upgrade settings to change how GKE upgrades nodes"
  default = {}
  # example of used fields

  #object({
  # strategy              = string
  # max_unavailable       = number
  # max_surge             = number
  #})
}

variable "node_version" { #Required
  type = string
  description = "The Kubernetes version for the nodes in this pool."
}

variable "placement_policy" { #Optional
  type = any
  description = "Specifies a custom placement policy for the nodes."
  default = {}
  # example of used fields

  #object({
  # type                  = string #Required
  # policy_name           = string #Optional
  # tpu_topology          = string #Optional
  #})
}