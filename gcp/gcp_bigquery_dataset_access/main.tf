locals {
  iam_to_primitive = {
    "roles/bigquery.dataOwner"  = "OWNER"
    "roles/bigquery.dataEditor" = "WRITER"
    "roles/bigquery.dataViewer" = "READER"
  }
}

resource "google_bigquery_dataset_access" "access" {
  project    = var.project
  dataset_id = google_bigquery_dataset.dataset.dataset_id
  role       = try(local.iam_to_primitive[var.role], var.role)

  domain         = var.domain != "" ? var.domain : null
  group_by_email = var.group_by_email != "" ? var.group_by_email : null
  user_by_email  = var.user_by_email != "" ? var.user_by_email : null
  special_group  = var.special_group != "" ? var.special_group : null
  iam_member     = var.iam_member != "" ? var.iam_member : null

  dynamic "view" {
    for_each = length(var.view) > 0 ? [true] : []

    content {
      project_id = var.view.project_id
      dataset_id = var.view.dataset_id
      table_id   = var.view.table_id
    }
  }

  dynamic "dataset" {
    for_each = length(var.dataset) > 0 ? [true] : []

    content {
      target_types = ["VIEWS"]

      dataset {
        project_id = var.dataset.project_id
        dataset_id = var.dataset.dataset_id
      }
    }
  }

  dynamic "routine" {
    for_each = length(var.routine) > 0 ? [true] : []

    content {
      project_id = var.routine.project_id
      dataset_id = var.routine.dataset_id
      routine_id = var.routine.routine_id
    }
  }

}
