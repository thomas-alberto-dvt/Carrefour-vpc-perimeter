#################################
# Dataplex Glossary (Principal) #
#################################

resource "google_dataplex_glossary" "glossary" {
  project      = var.project
  display_name = var.glossary_display_name
  location     = var.glossary_location
  glossary_id  = var.glossary_id
  description  = var.glossary_description
  labels       = var.glossary_labels

  timeouts {
    create = var.glossary_timeouts.create
    update = var.glossary_timeouts.update
    delete = var.glossary_timeouts.delete
  }
}

################################
# Dataplex Glossary Categories #
################################

resource "google_dataplex_glossary_category" "category" {
  for_each = var.categories

  project      = var.project
  display_name = each.value.display_name
  
  parent       = google_dataplex_glossary.glossary.name
  
  location     = var.glossary_location 
  
  # CORRECCIÓN: Usar replace() para el ID válido de GCP
  category_id  = replace(each.key, "_", "-")
  
  description  = each.value.description
  labels       = var.glossary_labels 
  glossary_id  = google_dataplex_glossary.glossary.glossary_id 

  timeouts {
    create = var.category_timeouts.create
    update = var.category_timeouts.update
    delete = var.category_timeouts.delete
  }
}

##############################
# Dataplex Glossary Terms #
##############################

resource "google_dataplex_glossary_term" "term" {
  for_each = var.terms_flat

  project      = var.project
  display_name = each.value.display_name
  
  # CORRECCIÓN FINAL: Usar la clave original (each.value.category_id) para indexar el recurso de categoría en Terraform
  parent       = google_dataplex_glossary_category.category[each.value.category_id].name
  
  location     = var.glossary_location
  
  # CORRECCIÓN: Aplicar replace() al term_id para hacerlo válido en GCP
  term_id      = replace(each.value.term_id, "_", "-")
  
  description  = each.value.description
  labels       = var.glossary_labels
  glossary_id  = google_dataplex_glossary.glossary.glossary_id

  timeouts {
    create = var.term_timeouts.create
    update = var.term_timeouts.update
    delete = var.term_timeouts.delete
  }
}