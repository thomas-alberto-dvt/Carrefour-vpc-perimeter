locals {
  default_table_expiration_ms     = var.default_partition_expiration_ms > 0 || var.default_table_expiration_ms == 0 ? null : max(var.default_table_expiration_ms, 3600000)
  default_partition_expiration_ms = var.default_partition_expiration_ms > 0 ? var.default_partition_expiration_ms : null
  iam_to_primitive = {
    "roles/bigquery.dataOwner"  = "OWNER"
    "roles/bigquery.dataEditor" = "WRITER"
    "roles/bigquery.dataViewer" = "READER"
  }
}

resource "google_bigquery_dataset" "dataset" {
  project  = var.project
  location = var.region

  dataset_id    = var.dataset_id
  friendly_name = coalesce(var.friendly_name, var.dataset_id)
  description   = var.description
  labels        = var.labels

  max_time_travel_hours           = var.max_time_travel_hours
  delete_contents_on_destroy      = var.delete_contents_on_destroy
  default_table_expiration_ms     = local.default_table_expiration_ms
  default_partition_expiration_ms = local.default_partition_expiration_ms

  dynamic "access" {
    for_each = var.access

    content {
      domain         = try(access.value.domain, "")
      group_by_email = try(access.value.group_by_email, "")
      special_group  = try(access.value.special_group, "")
      user_by_email  = try(access.value.user_by_email, "")
      role           = lookup(local.iam_to_primitive, try(access.value.role, ""), try(access.value.role, ""))

      dynamic "view" {
        for_each = length(try(access.value.view, {})) > 0 ? [true] : []

        content {
          project_id = access.value.view.project_id
          dataset_id = access.value.view.dataset_id
          table_id   = access.value.view.table_id
        }
      }

      dynamic "dataset" {
        for_each = length(try(access.value.dataset, {})) > 0 ? [true] : []

        content {
          dataset {
            project_id = access.value.dataset.project_id
            dataset_id = access.value.dataset.dataset_id
          }
          target_types = ["VIEWS"]
        }
      }

      dynamic "routine" {
        for_each = length(try(access.value.routine, {})) > 0 ? [true] : []

        content {
          project_id = access.value.routine.project_id
          dataset_id = access.value.routine.dataset_id
          routine_id = access.value.routine.routine_id
        }
      }
    }
  }
}
