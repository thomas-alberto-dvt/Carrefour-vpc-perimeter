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

variable "domains" {
  description = "List of domains to include in the certificate"
  type        = list(string)
}

variable "name" {
  description = "Certificate name"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "recreable_certificate" {
  # This resource should be used with extreme caution! Provisioning an SSL certificate is complex. 
  # Ensure that you understand the lifecycle of a certificate before attempting complex tasks like 
  # cert rotation automatically. This resource will "return" as soon as the certificate object is 
  # created, but post-creation the certificate object will go through a "provisioning" process. 
  # The provisioning process can complete only when the domain name for which the certificate is 
  # created points to a target pool which, itself, points at the certificate. Depending on your 
  # DNS provider, this may take some time, and migrating from self-managed certificates to 
  # Google-managed certificates may entail some downtime while the certificate provisions
  description = "Set to true if you need to modify the certificate in the future"
  type        = bool
  default     = false
}
