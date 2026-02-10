variable "name"{
  type = string
  description = "Disk name"
}

variable "replica_zones" {
  type = list(string)
  description = "Replication Zones"
}

variable "description" {
  type = string
  description = "Disk Description"
  default = ""
}

variable "labels" {
  type = map(string)
  description = "Disk labels"
  default = {}
}

variable "size" {
  type = number
  description = "Size of the PD in GB"
  default = 200
}

variable "physical_block_size_bytes" {
  type = number
  description = "Physical block size of the persistent disk, in bytes"
  default = 4096
}

variable "type" {
  type = string
  description = "URL of the disk type resource describing which disk type to use to create the disk"
  default = "pd-standard"
}

variable "source_disk" {
  type = string
  description = "The source disk used to create this disk."
  default = ""
}

variable "licenses" {
  type = list(string)
  description = "Any applicable license URI."
  default = []
}

variable "region" {
  type = string
  description = "A reference to the region where the disk resides."
}

variable "snapshot" {
  type = string
  description = "The source snapshot used to create this disk"
  default = ""
}

variable "project" {
  type = string
  description = "Disk project"
}

variable "async_primary_disk" {
  type = any
  description = "Primary disk for asynchronous disk replication"
  default = {}
#   type = object({
#     disk = string
#   })
}

variable "guest_os_features" {
  type = any
  description = " A list of features to enable on the guest operating system"
  default = {}
#   type = object({
#     type = string
#   })
}

variable "disk_encryption_key" {
  type = any
  description = "Encrypts the disk using a customer-supplied encryption key"
  default = {}
#   type = object({
#     raw_key = string
#   })
}

variable "source_snapshot_encryption_key" {
  type = any
  description = "The customer-supplied encryption key of the source snapshot"
  default = {}
#   type = object({
#     raw_key = string
#   })
}