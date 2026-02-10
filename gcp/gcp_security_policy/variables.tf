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
  description = "Security policy name"
  type        = string
}

#######################################
# Optional resource variables section #
#######################################

variable "description" {
  description = "Security policy description"
  type        = string
  default     = ""
}

variable "type" {
  description = "The type indicates the intended use of the security policy. This field can be set only at resource creation time"
  type        = string # possible values are: CLOUD_ARMOR, CLOUD_ARMOR_EDGE, CLOUD_ARMOR_INTERNAL_SERVICE
  default     = "CLOUD_ARMOR"
}

variable "default_action" {
  description = "Default rule for all unmatched inbound traffic, possible values are: allow, deny(403, 404 or 502)"
  type        = string
  default     = "deny(403)"
}

variable "advanced_options_config" {
  description = "Set to enable if you want to parse the JSON content of POST requests bodies to evict the false positives in WAF rules evaluation"
  type = object({
    json_parsing  = string       # optional, possible values are: DISABLED (default), STANDARD
    content_types = list(string) # optional
    log_level     = string       # optional, possible values are: NORMAL (default), VERBOSE
  })
  default = {
    json_parsing  = "DISABLED"
    content_types = null
    log_level     = "NORMAL"
  }
}

variable "adaptive_protection_config" {
  description = ""
  type = object({
    enable          = bool   # optional, default false
    rule_visibility = string # optional, possible values are: STANDARD, PREMIUM
  })
  default = {
    enable          = false
    rule_visibility = null
  }
}

variable "rules" {
  description = "List of rules"
  type        = list(any)
  default     = []

  # example of used fields

  # type = list(object({
  #   description = string # optional, default "Rule $PRIORITY"
  #   action      = string # required, possible values are: allow, deny(403, 404 or 502), rate_based_ban, redirect, throttle
  #   priority    = number # required
  #   preview     = bool   # optional, default false

  #   expression  = string       # optional, incompatible with ranges
  #   ranges      = list(string) # optional, incompatible with expression

  #   ban_duration_sec    = number # optional, required if action is rate_based_ban
  #   enforce_on_key      = string # optional, default ALL, possible values are: ALL, IP, HTTP_HEADER, XFF_IP, HTTP_COOKIE
  #   enforce_on_key_name = string # optional, required if enforce_on_key is HTTP_HEADER or HTTP_COOKIE
  #   exceed_action       = string # optional, possible values are: deny(403, 404 or 502)

  #   ban_threshold_count           = number # optional, required if action is rate_based_ban
  #   ban_threshold_interval        = number # optional, required if action is rate_based_ban
  #   rate_limit_threshold_count    = number # optional, required if action is rate_based_ban
  #   rate_limit_threshold_interval = number # optional, required if action is rate_based_ban

  #   redirect_type   = string # optional, required if action is "redirect", possible values are: EXTERNAL_302, GOOGLE_RECAPTCHA
  #   redirect_target = string # optional, required if action is "redirect" and redirect_type is "EXTERNAL_302"
  # }))
}
