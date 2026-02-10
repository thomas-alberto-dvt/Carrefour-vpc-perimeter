locals {
  project_id      = var.sink_type == "project" ? google_logging_project_sink.project_sink[0].id : ""
  folder_id       = var.sink_type == "folder" ? google_logging_folder_sink.folder_sink[0].id : ""
  organization_id = var.sink_type == "organization" ? google_logging_organization_sink.organization_sink[0].id : ""
  billing_id      = var.sink_type == "billing" ? google_logging_billing_account_sink.billing_sink[0].id : ""
  id              = "${local.project_id}${local.folder_id}${local.organization_id}${local.billing_id}"

  project_writer      = var.sink_type == "project" ? google_logging_project_sink.project_sink[0].writer_identity : ""
  folder_writer       = var.sink_type == "folder" ? google_logging_folder_sink.folder_sink[0].writer_identity : ""
  organization_writer = var.sink_type == "organization" ? google_logging_organization_sink.organization_sink[0].writer_identity : ""
  billing_writer      = var.sink_type == "billing" ? google_logging_billing_account_sink.billing_sink[0].writer_identity : ""
  writer_identity     = "${local.project_writer}${local.folder_writer}${local.organization_writer}${local.billing_writer}"

  destination = length(regexall("^${var.destination_type}.googleapis.com/.{1,}$", var.destination)) > 0 ? var.destination : replace("${var.destination_type}.googleapis.com/${var.destination}", "////", "//")
}

resource "google_logging_project_sink" "project_sink" {
  count = var.sink_type == "project" ? 1 : 0

  project     = var.project
  name        = var.name
  description = var.description
  disabled    = var.disabled

  destination            = local.destination
  filter                 = var.filter
  unique_writer_identity = var.unique_writer_identity

  dynamic "bigquery_options" {
    for_each = var.use_partitioned_tables && var.unique_writer_identity ? [true] : []

    content {
      use_partitioned_tables = var.use_partitioned_tables
    }
  }

  dynamic "exclusions" {
    for_each = var.exclusions

    content {
      name        = exclusions.key
      description = try(exclusions.value.description, "")
      filter      = exclusions.value.filter
      disabled    = try(exclusions.value.disabled, false)
    }
  }
}

resource "google_logging_folder_sink" "folder_sink" {
  count = var.sink_type == "folder" ? 1 : 0

  name        = var.name
  description = var.description
  disabled    = var.disabled

  folder           = var.folder
  include_children = var.include_children

  destination = local.destination
  filter      = var.filter

  dynamic "bigquery_options" {
    for_each = var.use_partitioned_tables ? [true] : []

    content {
      use_partitioned_tables = var.use_partitioned_tables
    }
  }

  dynamic "exclusions" {
    for_each = var.exclusions

    content {
      name        = exclusions.key
      description = try(exclusions.value.description, "")
      filter      = exclusions.value.filter
      disabled    = try(exclusions.value.disabled, false)
    }
  }
}

resource "google_logging_organization_sink" "organization_sink" {
  count = var.sink_type == "organization" ? 1 : 0

  name        = var.name
  description = var.description
  disabled    = var.disabled

  org_id           = var.org_id
  include_children = var.include_children

  destination = local.destination
  filter      = var.filter

  dynamic "bigquery_options" {
    for_each = var.use_partitioned_tables ? [true] : []

    content {
      use_partitioned_tables = var.use_partitioned_tables
    }
  }

  dynamic "exclusions" {
    for_each = var.exclusions

    content {
      name        = exclusions.key
      description = try(exclusions.value.description, "")
      filter      = exclusions.value.filter
      disabled    = try(exclusions.value.disabled, false)
    }
  }
}

resource "google_logging_billing_account_sink" "billing_sink" {
  count = var.sink_type == "billing" ? 1 : 0

  name        = var.name
  description = var.description
  disabled    = var.disabled

  billing_account = var.billing_account

  destination = local.destination
  filter      = var.filter

  dynamic "bigquery_options" {
    for_each = var.use_partitioned_tables ? [true] : []

    content {
      use_partitioned_tables = var.use_partitioned_tables
    }
  }

  dynamic "exclusions" {
    for_each = var.exclusions

    content {
      name        = exclusions.key
      description = try(exclusions.value.description, "")
      filter      = exclusions.value.filter
      disabled    = try(exclusions.value.disabled, false)
    }
  }
}

resource "google_pubsub_topic_iam_member" "topic_member" {
  count = var.destination_type == "pubsub" && var.unique_writer_identity ? 1 : 0

  project = split("/", local.destination)[2]
  topic   = split("/", local.destination)[4]
  role    = "roles/pubsub.publisher"
  member  = local.writer_identity
}

resource "google_storage_bucket_iam_member" "bucket_member" {
  count = var.destination_type == "storage" && var.unique_writer_identity ? 1 : 0

  bucket = local.destination
  role   = "roles/storage.objectAdmin"
  member = local.writer_identity
}

resource "google_bigquery_dataset_iam_member" "dataset_member" {
  count = var.destination_type == "bigquery" && var.unique_writer_identity ? 1 : 0

  project    = split("/", local.destination)[2]
  dataset_id = replace(local.destination, "bigquery.googleapis.com/", "")
  role       = "roles/bigquery.dataEditor"
  member     = local.writer_identity
}
