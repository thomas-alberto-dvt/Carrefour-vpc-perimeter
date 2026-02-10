locals {
  name                 = var.name != "" ? var.name : "c4-sp-${trim(substr("${var.tag}", 0, 63 - length("c4-sp-bucket-${var.env}")), "-")}-bucket-${var.env}"
  sa_to_create         = { for sa_key, sa_value in var.service_accounts : sa_key => try(sa_value.sa_name, "") != "" ? sa_value.sa_name : "${trim(substr("${sa_value.sa_tag}", 0, 30 - length("-bucket-${var.env}")), "-")}-bucket-${var.env}" if try(sa_value.sa_email, "") == "" }
  custom_roles         = { for role_value in var.bindings : "${var.name}-${role_value.sa_key}" => role_value.sa_permissions if length(try(role_value.sa_permissions, [])) > 0 }
  group_custom_roles   = { for role_value in var.group_bindings : "${var.name}-${role_value.group_key}" => role_value.group_permissions if length(try(role_value.group_permissions, [])) > 0 }
  special_custom_roles = { for role_value in var.special_bindings : "${var.name}-${role_value.su_key}" => role_value.su_permissions if length(try(role_value.su_permissions, [])) > 0 }
  sa_mails = merge(
    { for sa_key, sa_value in var.service_accounts : sa_key => sa_value.sa_email if try(sa_value.sa_email, "") != "" },
    { for sa_key, sa_value in google_service_account.service_accounts : sa_key => sa_value.email }
  )
  group_mails   = { for group_key, group_value in var.groups : group_key => group_value.group_email if try(group_value.group_email, "") != "" }
  special_users = { for su_key, su_value in var.special_users : su_key => su_value.special_user if try(su_value.special_user, "") != "" }
}

resource "google_storage_bucket" "default" {
  project  = var.project
  name     = local.name
  location = var.region
  labels   = { for key, value in merge(var.labels, { bucket = local.name }) : lower(key) => lower(replace(value, "/[^a-zA-Z0-9_\\-]/", "_")) }

  force_destroy               = var.force_destroy
  storage_class               = var.storage_class
  default_event_based_hold    = var.default_event_based_hold
  uniform_bucket_level_access = var.uniform_bucket_level_access
  # public_access_prevention    = var.public_access_prevention

  dynamic "lifecycle_rule" {
    for_each = var.lifecycle_rules

    content {
      action {
        type          = lifecycle_rule.value.action
        storage_class = lifecycle_rule.value.action == "SetStorageClass" ? try(lifecycle_rule.value.storage_class, "STANDARD") : try(lifecycle_rule.value.action_storage_class, null)
      }

      condition {
        age                        = try(lifecycle_rule.value.condition.age, null)
        created_before             = try(lifecycle_rule.value.condition.created_before, null)
        with_state                 = try(lifecycle_rule.value.condition.with_state, null)
        matches_storage_class      = try(lifecycle_rule.value.condition.matches_storage_class, null) # list [STANDARD, MULTI_REGIONAL, REGIONAL, NEARLINE, COLDLINE, ARCHIVE, DURABLE_REDUCED_AVAILABILITY ]
        matches_prefix             = try(lifecycle_rule.value.condition.matches_prefix, null)
        matches_suffix             = try(lifecycle_rule.value.condition.matches_suffix, null)
        num_newer_versions         = try(lifecycle_rule.value.condition.num_newer_versions, null)
        custom_time_before         = try(lifecycle_rule.value.condition.custom_time_before, null)
        days_since_custom_time     = try(lifecycle_rule.value.condition.days_since_custom_time, null)
        days_since_noncurrent_time = try(lifecycle_rule.value.condition.days_since_noncurrent_time, null)
        noncurrent_time_before     = try(lifecycle_rule.value.condition.noncurrent_time_before, null)
      }
    }
  }

  versioning {
    enabled = var.versioning
  }

  dynamic "website" {
    for_each = length(var.website) != 0 ? [var.website] : []

    content {
      main_page_suffix = try(website.value.main_page_suffix, null)
      not_found_page   = try(website.value.not_found_page, null)
    }
  }

  dynamic "retention_policy" {
    for_each = length(var.retention_policy) != 0 ? [var.retention_policy] : []

    content {
      is_locked        = try(retention_policy.value.is_locked, null)
      retention_period = try(retention_policy.value.retention_period, null)
    }
  }

  dynamic "cors" {
    for_each = var.cors

    content {
      origin          = try(cors.value.origin, null)
      method          = try(cors.value.method, null)
      response_header = try(cors.value.response_header, null)
      max_age_seconds = try(cors.value.max_age_seconds, null)
    }
  }

  dynamic "logging" {
    for_each = length(var.logging) != 0 ? [var.logging] : []

    content {
      log_bucket        = try(logging.value.log_bucket, null)
      log_object_prefix = try(logging.value.log_object_prefix, null)
    }
  }

  dynamic "encryption" {
    for_each = var.kms_key_name != "" ? [true] : []

    content {
      default_kms_key_name = var.kms_key_name
    }
  }

  lifecycle {
    ignore_changes = [
      location
    ]
  }
}

resource "google_service_account" "service_accounts" {
  for_each = local.sa_to_create

  # Máximo 30 caracteres permitiendo, números, letras y guiones.
  # Tiene que comenzar por letra y terminar con letra o número.
  account_id = each.value
}

resource "google_project_iam_custom_role" "custom_roles" {
  for_each = local.custom_roles

  project     = var.project
  role_id     = replace(title(replace("${each.key}-sa-custom-role", "-", " ")), " ", "")
  title       = "${each.key}-sa-custom-role"
  permissions = each.value
}

resource "google_storage_bucket_iam_member" "bucket_iam_member" {
  for_each = { for index, binding in var.bindings : index => binding }

  bucket = google_storage_bucket.default.name
  member = "serviceAccount:${local.sa_mails[each.value.sa_key]}"
  role   = length(try(each.value.sa_permissions, [])) == 0 ? each.value.sa_role : google_project_iam_custom_role.custom_roles["${each.value.bucket_key}-${each.value.sa_key}"].id

  depends_on = [
    google_storage_bucket.default,
    google_service_account.service_accounts,
    google_project_iam_custom_role.custom_roles
  ]
}

resource "google_project_iam_custom_role" "group_custom_roles" {
  for_each = local.group_custom_roles

  project     = var.project
  role_id     = replace(title(replace("${each.key}-group-custom-role", "-", " ")), " ", "")
  title       = "${each.key}-group-custom-role"
  permissions = each.value
}

resource "google_storage_bucket_iam_member" "bucket_iam_member_groups" {
  for_each = { for index, binding in var.group_bindings : index => binding }

  bucket = google_storage_bucket.default.name
  member = "group:${local.group_mails[each.value.group_key]}"
  role   = length(try(each.value.group_permissions, [])) == 0 ? each.value.group_role : google_project_iam_custom_role.group_custom_roles["${each.value.bucket_key}-${each.value.group_key}"].id

  depends_on = [
    google_storage_bucket.default,
    google_project_iam_custom_role.group_custom_roles
  ]
}

resource "google_project_iam_custom_role" "special_custom_roles" {
  for_each = local.special_custom_roles

  project     = var.project
  role_id     = replace(title(replace("${each.key}-special-custom-role", "-", " ")), " ", "")
  title       = "${each.key}-special-custom-role"
  permissions = each.value
}

resource "google_storage_bucket_iam_member" "bucket_iam_member_special_users" {
  for_each = { for index, binding in var.special_bindings : index => binding }

  bucket = google_storage_bucket.default.name
  member = local.special_users[each.value.su_key]
  role   = length(try(each.value.su_permissions, [])) == 0 ? each.value.su_role : google_project_iam_custom_role.special_custom_roles["${each.value.bucket_key}-${each.value.su_key}"].id

  depends_on = [
    google_storage_bucket.default,
    google_project_iam_custom_role.special_custom_roles
  ]
}
