resource "google_bigquery_data_transfer_config" "transfer" {
  project                     = var.project
  display_name                = var.display_name
  data_source_id              = var.data_source_id
  params                      = var.params
  destination_dataset_id      = var.destination_dataset_id
  location                    = var.location

  schedule                    = var.schedule
  notification_pubsub_topic   = var.notification_pubsub_topic
  data_refresh_window_days    = var.data_refresh_window_days
  disabled                    = var.disabled

  service_account_name        = var.service_account_name

  dynamic "schedule_options" {
    for_each = [var.schedule_options]
    content {
      disable_auto_scheduling = schedule_options.value.disable_auto_scheduling
      start_time              = schedule_options.value.start_time
      end_time                = schedule_options.value.end_time
    }
  }

  dynamic "email_preferences" {
    for_each = var.email_preferences.enable_failure_email ? [var.email_preferences] : []
    content {
      enable_failure_email = email_preferences.value.enable_failure_email
    }
  }

  dynamic "encryption_configuration" {
    for_each = var.encryption_configuration.kms_key_name != "" ? [var.encryption_configuration] : []
    content {
      kms_key_name = encryption_configuration.value.kms_key_name
    }
  }

  #dynamic "sensitive_params" {
  #  for_each = var.sensitive_params.secret_access_key != "" ? [var.sensitive_params] : []
  #  content {
  #    secret_access_key_wo = sensitive_params.value.secret_access_key
  #  }s
  #}

  #timeouts {
  #  create = var.timeouts.create
  #  update = var.timeouts.update
  #  delete = var.timeouts.delete
  #}
}