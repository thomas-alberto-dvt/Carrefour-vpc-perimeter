resource "google_bigquery_analytics_hub_data_exchange" "exchange" {
    project          = var.project
    data_exchange_id = var.data_exchange_id
    display_name     = (var.display_name != "") ? var.display_name : var.data_exchange_id
    location         = var.location
    
    description     = var.description
    primary_contact = var.primary_contact
    documentation   = var.documentation
    icon            = var.icon
    #sharing_environment_config {
    #    default_exchange_config {
    #    }
    #    dcr_exchange_config {
    #      
    #    }
    #  
    #}
}


# IAM
resource "google_bigquery_analytics_hub_data_exchange_iam_member" "exchange_owner_group" {
    for_each = toset(var.owner_group)

    data_exchange_id = var.data_exchange_id
    member = "group:${each.value}"
    role = "roles/analyticshub.admin"
    
    depends_on = [
        google_bigquery_analytics_hub_data_exchange.exchange
    ]
}

resource "google_bigquery_analytics_hub_data_exchange_iam_member" "exchange_owner_sa" {
    for_each = toset(var.owner_sa)

    data_exchange_id = var.data_exchange_id
    member = "serviceAccount:${each.value}"
    role = "roles/analyticshub.admin"
    
    depends_on = [
        google_bigquery_analytics_hub_data_exchange.exchange
    ]
}

resource "google_bigquery_analytics_hub_data_exchange_iam_member" "exchange_publisher_group" {
    for_each = toset(var.publisher_group)

    data_exchange_id = var.data_exchange_id
    member = "group:${each.value}"
    role = "projects/${var.project}/roles/auroraBigQueryPublisherCustomRole"
    
    depends_on = [
        google_bigquery_analytics_hub_data_exchange.exchange
    ]
}

resource "google_bigquery_analytics_hub_data_exchange_iam_member" "exchange_publisher_sa" {
    for_each = toset(var.publisher_sa)

    data_exchange_id = var.data_exchange_id
    member = "serviceAccount:${each.value}"
    role = "projects/${var.project}/roles/auroraBigQueryPublisherCustomRole"
    
    depends_on = [
        google_bigquery_analytics_hub_data_exchange.exchange
    ]
}
resource "google_bigquery_analytics_hub_data_exchange_iam_member" "exchange_subscriber_group" {
    for_each = toset(var.subscriber_group)

    data_exchange_id = var.data_exchange_id
    member = "group:${each.value}"
    role = "roles/analyticshub.subscriber"
    
    depends_on = [
        google_bigquery_analytics_hub_data_exchange.exchange
    ]
}

resource "google_bigquery_analytics_hub_data_exchange_iam_member" "exchange_subscriber_sa" {
    for_each = toset(var.subscriber_sa)

    data_exchange_id = var.data_exchange_id
    member = "serviceAccount:${each.value}"
    role = "roles/analyticshub.subscriber"
    
    depends_on = [
        google_bigquery_analytics_hub_data_exchange.exchange
    ]
}
