resource "google_dataplex_entry" "entry" {
  project  = var.project
  location = var.location
  entry_id = var.entry_id
  
  entry_group_id       = var.entry_group_id
  entry_type           = var.entry_type 
  parent_entry         = var.parent_entry
  fully_qualified_name = var.fully_qualified_name

  ###########
  # ASPECTS #
  ###########

  dynamic "aspects" {
    for_each = var.aspects
    content {
      aspect_key  = aspects.value.aspect_key
      
      dynamic "aspect" { 
        for_each = [1] 
        content {
          data = aspects.value.aspect_data
        }
      }
    }
  }

  ################
  # ENTRY_SOURCE #
  ################
  
  dynamic "entry_source" {
    for_each = var.entry_source != null ? [var.entry_source] : []
    content {
      resource = entry_source.value.resource
      platform = entry_source.value.platform
      system   = entry_source.value.system
    }
  }

  timeouts {
    create = try(var.timeouts.create, "20m")
    update = try(var.timeouts.update, "20m")
    delete = try(var.timeouts.delete, "20m")
  }
}