variable "access_policy_id" {
  description = "ID numérico de la Access Context Manager Policy (sin el prefijo 'accessPolicies/')."
  type        = string
}

variable "project_numbers" {
  description = "Lista de números de proyecto a incluir en el perimeter (no IDs de proyecto). Formato: ['123456789', '987654321']"
  type        = list(string)
}

variable "billing_project_id" {
  description = "ID del proyecto para billing y quota de las llamadas API"
  type        = string
}

variable "perimeter_name" {
  description = "Nombre del service perimeter"
  type        = string
}

variable "perimeter_description" {
  description = "Descripción del service perimeter"
  type        = string
}

variable "perimeter_dry_run_only" {
  description = "Si es true, el perímetro se configura solo en dry-run (no enforcement)"
  type        = bool
}

variable "restricted_services" {
  description = "Lista de servicios de GCP a restringir en el perimeter"
  type        = list(string)
}

variable "access_level_members" {
  description = "Lista de miembros que tendrán acceso. Formato: ['user:email@domain.com', 'serviceAccount:sa@project.iam.gserviceaccount.com']"
  type        = list(string)
}

variable "access_level_ip_ranges" {
  description = "Lista de rangos IP permitidos en formato CIDR"
  type        = list(string)
}

variable "enable_vpc_accessible_services" {
  description = "Habilitar restricción de servicios accesibles desde VPC"
  type        = bool
}

variable "vpc_accessible_services" {
  description = "Lista de servicios accesibles cuando enable_vpc_accessible_services está habilitado"
  type        = list(string)
}

variable "shared_resources" {
  description = "Mapa de recursos compartidos con Bridge perimeters. Debe contener el atributo 'all' con una lista de recursos"
  type        = object({ all = list(string) })
}

variable "ingress_policies" {
  description = "Lista de políticas de ingreso. Formato: [{ from={ sources={ resources=[], access_levels=[] }, identities=[], identity_type=\"ID_TYPE\" }, to={ resources=[], operations={ \"SRV_NAME\"={ methods=[], permissions=[] }}}}]"
  type = list(object({
    title = optional(string, null)
    from = object({
      sources = optional(object({
        resources     = optional(list(string), [])
        access_levels = optional(list(string), [])
      }), {})
      identity_type = optional(string, null)
      identities    = optional(list(string), null)
    })
    to = object({
      operations = optional(map(object({
        methods     = optional(list(string), [])
        permissions = optional(list(string), [])
      })), {})
      roles     = optional(list(string), null)
      resources = optional(list(string), ["*"])
    })
  }))
}

variable "egress_policies" {
  description = "Lista de políticas de egreso. Formato: [{ from={ identities=[], identity_type=\"ID_TYPE\" }, to={ resources=[], operations={ \"SRV_NAME\"={ methods=[], permissions=[] }}}}]"
  type = list(object({
    title = optional(string, null)
    from = object({
      sources = optional(object({
        resources     = optional(list(string), [])
        access_levels = optional(list(string), [])
      }), {})
      identity_type = optional(string, null)
      identities    = optional(list(string), null)
    })
    to = object({
      operations = optional(map(object({
        methods     = optional(list(string), [])
        permissions = optional(list(string), [])
      })), {})
      roles              = optional(list(string), null)
      resources          = optional(list(string), ["*"])
      external_resources = optional(list(string), [])
    })
  }))
}

