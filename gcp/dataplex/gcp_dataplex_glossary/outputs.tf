output "glossary_name_full_path" {
  description = "The full resource name of the Dataplex Glossary (projects/.../locations/.../taxonomies/...)."
  value       = google_dataplex_glossary.glossary.name
}

output "glossary_id" {
  description = "The unique ID of the created glossary."
  value       = google_dataplex_glossary.glossary.glossary_id
}