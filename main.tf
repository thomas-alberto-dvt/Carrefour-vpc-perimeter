# ==============================================================================
# ACCESS CONTEXT MANAGER POLICY
# ==============================================================================
# Si en algún entorno quieres que Terraform cree la Access Policy, puedes usar el
# módulo local `modules/access-policy`. En este repo normalmente se deja comentado
# porque la policy ya fue creada manualmente.
#
# module "access_policy" {
#   source = "./modules/access-policy"
#
#   parent = "organizations/${var.organization_id}"
#   title  = var.access_policy_title
#
#   # Si aplica scoped policy a una carpeta:
#   # scopes = ["folders/${var.folder_id}"]
# }
#
# locals {
#   policy_id = module.access_policy.policy_id
# }

locals {
  policy_id = var.access_policy_id
}

# ==============================================================================
# ACCESS LEVEL (OPCIONAL)
# ==============================================================================
module "access_level_members" {
  count   = (length(var.access_level_members) > 0 || length(var.access_level_ip_ranges) > 0) ? 1 : 0
  source  = "terraform-google-modules/vpc-service-controls/google//modules/access_level"
  version = "~> 7.2"

  policy  = local.policy_id
  name    = "${var.perimeter_name}_access_level"
  members = var.access_level_members

  # Si hay IPs configuradas, agregarlas
  ip_subnetworks = var.access_level_ip_ranges
}

# ==============================================================================
# SERVICE PERIMETER
# ==============================================================================
# El perimeter define el perímetro de seguridad que protege los recursos de GCP.
# Los recursos dentro del perimeter pueden comunicarse entre sí, pero el acceso
# desde fuera está restringido.

module "regular_service_perimeter" {
  source  = "terraform-google-modules/vpc-service-controls/google//modules/regular_service_perimeter"
  version = "~> 7.2"

  policy         = local.policy_id
  perimeter_name = var.perimeter_name
  description    = var.perimeter_description

  # Enforced vs Dry-run
  # - Enforced (status): aplica restricciones
  # - Dry-run (spec): solo registra violaciones (no bloquea)
  resources = var.perimeter_dry_run_only ? [] : var.project_numbers

  access_levels = var.perimeter_dry_run_only ? [] : ((length(var.access_level_members) > 0 || length(var.access_level_ip_ranges) > 0) ? [module.access_level_members[0].name] : [])

  # Servicios restringidos
  # Solo estos servicios estarán sujetos a las restricciones del perimeter
  restricted_services = var.perimeter_dry_run_only ? [] : var.restricted_services

  # Recursos compartidos (opcional)
  # Permite compartir recursos específicos con otros perimeters
  shared_resources = var.shared_resources

  # VPC Accessible Services (opcional)
  # Nota: el módulo interpreta ["*"] como "sin restricción".
  vpc_accessible_services = var.perimeter_dry_run_only ? ["*"] : (var.enable_vpc_accessible_services ? var.vpc_accessible_services : ["*"])

  # Dry-run config (solo se aplica si perimeter_dry_run_only = true)
  resources_dry_run               = var.perimeter_dry_run_only ? var.project_numbers : []
  restricted_services_dry_run     = var.perimeter_dry_run_only ? var.restricted_services : []
  access_levels_dry_run           = var.perimeter_dry_run_only ? ((length(var.access_level_members) > 0 || length(var.access_level_ip_ranges) > 0) ? [module.access_level_members[0].name] : []) : []
  vpc_accessible_services_dry_run = var.perimeter_dry_run_only ? (var.enable_vpc_accessible_services ? var.vpc_accessible_services : ["*"]) : ["*"]

  # Políticas de Ingreso (opcional)
  # Controla qué puede entrar al perimeter
  ingress_policies         = var.perimeter_dry_run_only ? [] : var.ingress_policies
  ingress_policies_dry_run = var.perimeter_dry_run_only ? var.ingress_policies : []

  # Políticas de Egreso (opcional)
  # Controla qué puede salir del perimeter
  egress_policies         = var.perimeter_dry_run_only ? [] : var.egress_policies
  egress_policies_dry_run = var.perimeter_dry_run_only ? var.egress_policies : []
}
