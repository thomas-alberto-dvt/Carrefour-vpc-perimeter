#Official Doc: https://https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_forwarding_rule#example-usage---forwarding-rule-vpc-psc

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
  description = "Forwarding rule (PSC) name."
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
}

variable "target" {
  description = "Valid values: 'vpc-sc', 'all-apis', '<SERVICE-ATTACHMENT>'. For Private Service Connect forwarding rules that forward traffic to managed services, the target must be a service attachment."
  type        = string
}

variable "network" {
  description = "Name of the VPC where the Forwarding Rule/PSC will be deployed"
  type        = string
}

variable "ip_address" {
  description = "IP address resource"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "global_access" {
  description = "Boolean tu allow (true) or deny (false) global acess for the forwarding rule"
  type        = bool
  default     = true
}



