resource "google_binary_authorization_policy" "binary_auth_policy" {
  project = var.project

  default_admission_rule {
    evaluation_mode         = var.default_admission_rule.evaluation_mode
    enforcement_mode        = var.default_admission_rule.enforcement_mode
    require_attestations_by = try(var.default_admission_rule.require_attestations_by, [])
  }

  description = var.description

  global_policy_evaluation_mode = var.global_policy_evaluation_mode

  dynamic "admission_whitelist_patterns" {
    for_each = var.admission_whitelist_patterns

    content {
      name_pattern = admission_whitelist_patterns.value.name
    }
  }

  dynamic "cluster_admission_rules" {
    for_each = try(var.cluster_admission_rules, {})

    content {
      cluster                 = var.cluster_admission_rules.cluster
      evaluation_mode         = var.cluster_admission_rules.evaluation_mode
      enforcement_mode        = var.cluster_admission_rules.enforcement_mode
      require_attestations_by = try(var.cluster_admission_rules.require_attestations_by, [])
    }
  }
}
