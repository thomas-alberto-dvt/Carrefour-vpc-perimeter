#Official Doc: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/binary_authorization_policy#argument-reference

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

variable "default_admission_rule" {
  description = "Default admission rule for a cluster without a per-cluster admission rule."
  type = object({
    evaluation_mode         = string
    enforcement_mode        = string
    require_attestations_by = optional(list(string))
  })
}

#######################################
# Optional resource variables section #
#######################################

variable "description" {
  description = "A descriptive comment."
  type        = string
  default     = ""
}

variable "global_policy_evaluation_mode" {
  description = "Controls the evaluation of a Google-maintained global admission policy for common system-level images. Images not covered by the global policy will be subject to the project admission policy. Possible values are: ENABLE, DISABLE."
  type        = string
  default     = "ENABLE"
}

variable "admission_whitelist_patterns" {
  description = "A whitelist of image patterns to exclude from admission rules. If an image's name matches a whitelist pattern, the image's admission requests will always be permitted regardless of your admission rules."
  type        = list(object({
    name = string
  }))
  default     = []
}

variable "cluster_admission_rules" {
  description = "Per-cluster admission rules. An admission rule specifies either that all container images used in a pod creation request must be attested to by one or more attestors, that all pod creations will be allowed, or that all pod creations will be denied. There can be at most one admission rule per cluster spec."
  type        = map(any)
  default     = {}

  # example of used fields

  #object({
  #  cluster                 = string
  #  evaluation_mode         = string
  #  require_attestations_by = optional(list(string))
  #  enforcement_mode        = string
  #})
}
