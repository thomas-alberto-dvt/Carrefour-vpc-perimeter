resource "google_bigquery_connection" "bigquery_connection" {
  connection_id = var.connection_id
  location      = var.location
  friendly_name = var.friendly_name
  description   = var.description
  kms_key_name  = var.kms_key_name
  project       = var.project

  dynamic "cloud_sql" {
    for_each = length(var.cloud_sql) > 0 ? [true] : []

    content {
      instance_id = var.cloud_sql.instance_id
      database    = var.cloud_sql.database
      type        = var.cloud_sql.type
      credential {
        username = var.username
        password = var.password
      }
    }
  }

  dynamic "aws" {
    for_each = length(var.aws) > 0 ? [true] : []

    content {
      access_role {
        iam_role_id = aws.value.access_role.iam_role_id
      }
    }
  }

  dynamic "azure" {
    for_each = length(var.azure) > 0 ? [true] : []

    content {
      customer_tenant_id              = var.azure.customer_tenant_id
      federated_application_client_id = try(var.azure.federated_application_client_id, null)
    }
  }

  dynamic "cloud_spanner" {
    for_each = length(var.cloud_spanner) > 0 ? [true] : []

    content {
      database        = var.cloud_spanner.database
      use_parallelism = var.cloud_spanner.max_parallelism ? try(var.cloud_spanner.use_parallelism, false) : var.cloud_spanner.use_data_boost ? try(var.cloud_spanner.use_parallelism, false) : false
      max_parallelism = try(var.cloud_spanner.max_parallelism, 0)
      use_data_boost  = var.cloud_spanner.max_parallelism ? try(var.cloud_spanner.use_data_boost, false) : false
      database_role   = try(var.cloud_spanner.database_role, "")
    }
  }

  dynamic "spark" {
    for_each = length(var.spark) > 0 ? [true] : []

    content {

      dynamic "metastore_service_config" {
        for_each = lookup(spark.value, "metastore_service_config", [])

        content {
          metastore_service = metastore_service_config.value.metastore_service
        }
      }

      dynamic "spark_history_server_config" {
        for_each = lookup(spark.value, "spark_history_server_config", [])

        content {
          dataproc_cluster = spark_history_server_config.value.dataproc_cluster
        }
      }
    }
  }

  dynamic "cloud_resource" {
    for_each = var.cloud_resource != null && length(keys(var.cloud_resource)) > 0 ? [1] : []
  
  content {}
  }
}