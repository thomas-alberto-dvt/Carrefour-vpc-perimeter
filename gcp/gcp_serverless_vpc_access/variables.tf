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

variable "network_name" {
  description = "VPC network name"
  type        = string
}

variable "ip_cidr_range" {
  description = "Desired range to the serverless vpc access"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "name" {
  description = "SVA custom name, default depends on routable value"
  type        = string
  default     = ""
}

variable "region" {
  description = "Region"
  type        = string
  default     = "europe-west1"
}

variable "routable" {
  description = "Set to true if you need to route the traffic to onpremise"
  type        = bool
  default     = false
}

variable "subnet_name" {
  description = "The subnet in which to house the connector"
  type        = string
  default     = ""
}

variable "subnet_project" {
  description = "Project where the subnet is located"
  type        = string
  default     = ""
}

variable "machine_type" {
  description = "Machine type of VM Instance underlying connector. Default is e2-micro"
  type        = string
  default     = "e2-micro"
}

variable "min_throughput" {
  description = "Minimum throughput of the connector in Mbps. Default and min is 200"
  type        = number
  default     = 0
}

variable "max_throughput" {
  description = "Maximum throughput of the connector in Mbps, must be greater than min_throughput. Default is 300"
  type        = number
  default     = 0
}

variable "min_instances" {
  description = "Minimum value of instances in autoscaling group underlying the connector"
  type        = number
  default     = 0
}

variable "max_instances" {
  description = "Maximum value of instances in autoscaling group underlying the connector"
  type        = number
  default     = 0
}
