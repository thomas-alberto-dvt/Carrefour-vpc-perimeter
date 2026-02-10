output "connection_id" {
  value = google_bigquery_connection.bigquery_connection.connection_id
}

output "cloud_sql_service_account_id" {
  value = length(google_bigquery_connection.bigquery_connection.cloud_sql) > 0 ? google_bigquery_connection.bigquery_connection.cloud_sql[0].service_account_id : null
}

output "aws_access_role_identity" {
  value =  length(google_bigquery_connection.bigquery_connection.aws) > 0 ? google_bigquery_connection.bigquery_connection.aws[0].access_role[0].identity : null
}

output "azure_application" {
  value = length(google_bigquery_connection.bigquery_connection.azure) > 0 ? google_bigquery_connection.bigquery_connection.azure[0].application : null
}

output "azure_client_id" {
  value = length(google_bigquery_connection.bigquery_connection.azure) > 0 ? google_bigquery_connection.bigquery_connection.azure[0].client_id : null
}

output "azure_object_id" {
  value = length(google_bigquery_connection.bigquery_connection.azure) > 0 ? google_bigquery_connection.bigquery_connection.azure[0].object_id : null
}

output "azure_redirect_uri" {
  value = length(google_bigquery_connection.bigquery_connection.azure) > 0 ? google_bigquery_connection.bigquery_connection.azure[0].redirect_uri : null
}

output "azure_identity" {
  value = length(google_bigquery_connection.bigquery_connection.azure) > 0 ? google_bigquery_connection.bigquery_connection.azure[0].identity : null
}

output "cloud_resource_service_account_id" {
  value = length(google_bigquery_connection.bigquery_connection.cloud_resource) > 0 ? google_bigquery_connection.bigquery_connection.cloud_resource[0].service_account_id : null
}

output "spark_service_account_id" {
  value = length(google_bigquery_connection.bigquery_connection.spark) > 0 ? google_bigquery_connection.bigquery_connection.spark[0].service_account_id : null
}