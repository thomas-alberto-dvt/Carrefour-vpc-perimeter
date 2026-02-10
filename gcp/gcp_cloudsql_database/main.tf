resource "google_sql_database" "database" {
  project         = var.project
  name            = var.name
  instance        = var.instance
  
  charset         = var.charset
  collation       = var.collation
  deletion_policy = var.deletion_policy
}
