output "url" {
  value = google_storage_bucket.default.url
}

output "self_link" {
  value = google_storage_bucket.default.self_link
}

output "name" {
  value = google_storage_bucket.default.name
}

output "location" {
  value = google_storage_bucket.default.location
}

output "sa_emails" {
  value = local.sa_mails
}

output "group_emails" {
  value = local.group_mails
}

output "special_users" {
  value = local.special_users
}

output "custom_roles" {
  value = merge({ for key, custom_role in google_project_iam_custom_role.custom_roles : key => custom_role.id })
}

output "group_custom_roles" {
  value = merge({ for key, custom_role in google_project_iam_custom_role.group_custom_roles : key => custom_role.id })
}

output "special_custom_roles" {
  value = merge({ for key, custom_role in google_project_iam_custom_role.special_custom_roles : key => custom_role.id })
}
