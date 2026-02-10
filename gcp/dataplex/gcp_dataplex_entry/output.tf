# Archivo: gcp_dataplex_entry/output.tf

output "entry_id" {
  description = "The fully qualified Data Catalog Entry ID (path)."
  value       = google_dataplex_entry.entry.id
}

output "entry_name" {
  description = "The name of the resource."
  value       = google_dataplex_entry.entry.name
}

output "entry_type" {
  description = "The Entry Type used."
  value       = google_dataplex_entry.entry.entry_type
}

# Archivo: gcp_dataplex_entry/output.tf

output "aspects_info" {
  description = "Detailed information about the aspects attached to the entry."
  value = {
    # Bucle EXTERNO: Construye un MAPA (usa idx =>) para las entradas.
    for idx, aspect_block in google_dataplex_entry.entry.aspects : idx => { 
      
      # Bucle INTERNO: Construye una LISTA (usa corchetes [] alrededor del 'for')
      # para los aspectos de esa entrada.
      aspects = [
        for a in aspect_block.aspect : {
          aspect_type = a.aspect_type
          path        = a.path
          create_time = a.create_time
          update_time = a.update_time
          data        = a.data
        }
      ]
    }
  }
}
