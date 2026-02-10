resource "google_dataplex_datascan" "primary" {

  project      = var.project
  location     = var.location
  data_scan_id = var.data_scan_id

  display_name = var.display_name
  description  = var.description
  labels       = var.labels

  ##############
  # Data block #
  ##############

  dynamic "data" {
    for_each = (
      var.data.resource != "" ? [{ resource = var.data.resource }] :
      var.data.entity   != "" ? [{ entity   = var.data.entity }] : []
    )

    content {
      resource = try(data.value.resource, null)
      entity   = try(data.value.entity, null)
    }
  }

  ##################### 
  # Data Profile Scan #
  ##################### 

  dynamic "data_profile_spec" {
    for_each = var.scan_type == "profile" && var.data_profile_spec != {} ? [var.data_profile_spec] : []
    content {
      sampling_percent = try(data_profile_spec.value.sampling_percent, 0.0)
      row_filter       = try(data_profile_spec.value.row_filter, "")

      dynamic "post_scan_actions" {
        for_each = try(data_profile_spec.value.post_scan_actions, null) != null ? [data_profile_spec.value.post_scan_actions] : []
        content {
          dynamic "bigquery_export" {
            for_each = try(post_scan_actions.value.bigquery_export, null) != null ? [post_scan_actions.value.bigquery_export] : []
            content {
              results_table = try(bigquery_export.value.results_table, "")
            }
          }
        }
      }

      dynamic "include_fields" {
        for_each = try(length(data_profile_spec.value.include_fields.field_names), 0) > 0 ? [data_profile_spec.value.include_fields] : []
        content {
          field_names = include_fields.value.field_names
        }
      }

      dynamic "exclude_fields" {
        for_each = try(length(data_profile_spec.value.exclude_fields.field_names), 0) > 0 ? [data_profile_spec.value.exclude_fields] : []
        content {
          field_names = exclude_fields.value.field_names
        }
      }
    }
  }

  #####################
  # Data Quality Scan #
  #####################

  dynamic "data_quality_spec" {
    for_each = var.scan_type == "quality" && var.data_quality_spec != {} ? [var.data_quality_spec] : []
    content {
      sampling_percent           = try(data_quality_spec.value.sampling_percent, 0.0)
      row_filter                 = try(data_quality_spec.value.row_filter, "")
      catalog_publishing_enabled = try(data_quality_spec.value.catalog_publishing_enabled, false)

      dynamic "post_scan_actions" {
        for_each = try(data_quality_spec.value.post_scan_actions, null) != null ? [data_quality_spec.value.post_scan_actions] : []
        content {
          dynamic "bigquery_export" {
            for_each = try(post_scan_actions.value.bigquery_export, null) != null ? [post_scan_actions.value.bigquery_export] : []
            content {
              results_table = try(bigquery_export.value.results_table, "")
            }
          }

          dynamic "notification_report" {
            for_each = try(post_scan_actions.value.notification_report, null) != null && length(try(post_scan_actions.value.notification_report.recipients.emails, [])) > 0 ? [post_scan_actions.value.notification_report] : []
            content {
              recipients {
                emails = try(notification_report.value.recipients.emails, [])
              }

              dynamic "score_threshold_trigger" {
                for_each = try(notification_report.value.score_threshold_trigger, null) != null ? [notification_report.value.score_threshold_trigger] : []
                content {
                  score_threshold = score_threshold_trigger.value.score_threshold
                }
              }

              dynamic "job_failure_trigger" {
                for_each = try(lookup(notification_report.value, "job_failure_trigger", false), false) ? [1] : []
                content {}
              }

              dynamic "job_end_trigger" {
                for_each = try(lookup(notification_report.value, "job_end_trigger", false), false) ? [1] : []
                content {}
              }
            }
          }
        }
      }

      # Rules
      dynamic "rules" {
        for_each = try(data_quality_spec.value.rules, [])
        content {
          column      = try(rules.value.column, "")
          dimension   = try(rules.value.dimension, "")
          threshold   = try(rules.value.threshold, 0.0)
          name        = try(rules.value.name, "")
          ignore_null = try(rules.value.ignore_null, false)
          description = try(rules.value.description, "")
          suspended   = try(rules.value.suspended, false)

          # FIX: Se cambia can() por validación explícita de nulidad para evitar bloques duplicados
          dynamic "non_null_expectation" {
            for_each = try(rules.value.non_null_expectation, null) != null ? [1] : []
            content {}
          }

          dynamic "range_expectation" {
            for_each = try(rules.value.range_expectation, null) != null ? [rules.value.range_expectation] : []
            content {
              min_value          = try(range_expectation.value.min_value, null)
              max_value          = try(range_expectation.value.max_value, null)
              strict_min_enabled = try(range_expectation.value.strict_min_enabled, false)
              strict_max_enabled = try(range_expectation.value.strict_max_enabled, false)
            }
          }

          dynamic "set_expectation" {
            for_each = try(rules.value.set_expectation, null) != null ? [rules.value.set_expectation] : []
            content {
              values = try(set_expectation.value.values, [])
            }
          }

          dynamic "regex_expectation" {
            for_each = try(rules.value.regex_expectation, null) != null ? [rules.value.regex_expectation] : []
            content {
              regex = try(regex_expectation.value.regex, "")
            }
          }

          dynamic "uniqueness_expectation" {
            for_each = try(rules.value.uniqueness_expectation, null) != null ? [1] : []
            content {}
          }

          dynamic "statistic_range_expectation" {
            for_each = try(rules.value.statistic_range_expectation, null) != null ? [rules.value.statistic_range_expectation] : []
            content {
              statistic          = try(statistic_range_expectation.value.statistic, "MIN")
              min_value          = try(statistic_range_expectation.value.min_value, null)
              max_value          = try(statistic_range_expectation.value.max_value, null)
              strict_min_enabled = try(statistic_range_expectation.value.strict_min_enabled, false)
              strict_max_enabled = try(statistic_range_expectation.value.strict_max_enabled, false)
            }
          }

          dynamic "row_condition_expectation" {
            for_each = try(rules.value.row_condition_expectation, null) != null ? [rules.value.row_condition_expectation] : []
            content {
              sql_expression = try(row_condition_expectation.value.sql_expression, "")
            }
          }

          dynamic "table_condition_expectation" {
            for_each = try(rules.value.table_condition_expectation, null) != null ? [rules.value.table_condition_expectation] : []
            content {
              sql_expression = try(table_condition_expectation.value.sql_expression, "")
            }
          }

          dynamic "sql_assertion" {
            for_each = try(rules.value.sql_assertion, null) != null ? [rules.value.sql_assertion] : []
            content {
              sql_statement = try(sql_assertion.value.sql_statement, "")
            }
          }
        }
      }
    }
  }

  #######################
  # Data Discovery Scan #
  #######################

  dynamic "data_discovery_spec" {
    for_each = var.scan_type == "discovery" && var.data_discovery_spec != {} ? [var.data_discovery_spec] : []
    content {
      dynamic "bigquery_publishing_config" {
        for_each = try(data_discovery_spec.value.bigquery_publishing_config, null) != null ? [data_discovery_spec.value.bigquery_publishing_config] : []
        content {
          table_type = bigquery_publishing_config.value.table_type
          connection = bigquery_publishing_config.value.connection
          location   = bigquery_publishing_config.value.location
          project    = bigquery_publishing_config.value.project
        }
      }

      dynamic "storage_config" {
        for_each = try(data_discovery_spec.value.storage_config, null) != null ? [data_discovery_spec.value.storage_config] : []
        content {
          include_patterns = try(storage_config.value.include_patterns, [])
          exclude_patterns = try(storage_config.value.exclude_patterns, [])

          dynamic "csv_options" {
            for_each = try(storage_config.value.csv_options, null) != null ? [storage_config.value.csv_options] : []
            content {
              header_rows             = try(csv_options.value.header_rows, 1)
              delimiter               = try(csv_options.value.delimiter, ",")
              encoding                = try(csv_options.value.encoding, "UTF-8")
              type_inference_disabled = try(csv_options.value.type_inference_disabled, false)
              quote                   = try(csv_options.value.quote, "\"")
            }
          }

          dynamic "json_options" {
            for_each = try(storage_config.value.json_options, null) != null ? [storage_config.value.json_options] : []
            content {
              encoding                = try(json_options.value.encoding, "UTF-8")
              type_inference_disabled = try(json_options.value.type_inference_disabled, false)
            }
          }
        }
      }
    }
  }

  ##################
  # Execution Spec #
  ##################
  
  dynamic "execution_spec" {
    for_each = var.execution_spec != {} ? [var.execution_spec] : []
    content {
      field = try(execution_spec.value.field, "")

      dynamic "trigger" {
        for_each = [execution_spec.value.trigger]
        content {
          dynamic "on_demand" {
            for_each = var.trigger_type == "on_demand" ? [1] : []
            content {}
          }

          dynamic "schedule" {
            for_each = var.trigger_type == "schedule" ? [1] : []
            content {
              cron = try(execution_spec.value.trigger.schedule.cron, "")
            }
          }
        }
      }
    }
  }

  ############
  # Timeouts #
  ############
  
  timeouts {
    create = var.create_timeout
    update = var.update_timeout
    delete = var.delete_timeout
  }
}