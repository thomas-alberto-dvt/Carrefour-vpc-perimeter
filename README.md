# VPC Service Controls - Terraform Module

Este proyecto contiene los módulos de Terraform para configurar VPC Service Controls en Google Cloud Platform.

## Estructura del Proyecto

```
├── main.tf                    # Configuración principal
├── variables.tf              # Definición de variables
├── outputs.tf                # Outputs del módulo
├── terraform.tfvars.example  # Ejemplo de valores de variables
├── versions.tf               # Versiones de Terraform y providers
└── modules/
  └── vpc-service-perimeter/  # Módulo reutilizable
```

## Requisitos Previos

### Permisos Necesarios

A nivel de organización:
- `roles/accesscontextmanager.policyAdmin`

### APIs Requeridas

- Access Context Manager API (`accesscontextmanager.googleapis.com`)
- Storage JSON API (`storage-api.googleapis.com`)
- Big Query API (`bigquery.googleapis.com`)

## Uso

1. Copiar el archivo de ejemplo de variables:
```bash
cp terraform.tfvars.example terraform.tfvars
```

2. Editar `terraform.tfvars` con tus valores

3. Inicializar Terraform:
```bash
terraform init
```

4. Revisar el plan:
```bash
terraform plan
```

5. Aplicar los cambios:
```bash
terraform apply
```

## Dry-run del perímetro (no bloquea, solo logs)

Terraform no tiene un `apply` realmente "dry-run" (eso es `terraform plan`), pero **VPC Service Controls sí** tiene modo *dry-run*.
En este repo:

- `create_service_perimeter` (default: `true`): crea o no crea el perímetro.
- `perimeter_dry_run_only` (default: `false`): si es `true`, el perímetro se despliega en **dry-run** (no aplica enforcement; registra violaciones en logs).

Comandos típicos:
- Crear perímetro en dry-run: `terraform apply -var perimeter_dry_run_only=true`
- Pasar a enforced: `terraform apply -var perimeter_dry_run_only=false`

## Sobre Aurora y Despliegue con YAML

Aurora es probablemente una herramienta de gestión de infraestructura que:
- **Consume módulos de Terraform**: Utiliza tus módulos `.tf` como base
- **Despliega con YAML**: Los clientes definen sus configuraciones en archivos YAML
- **Orquesta despliegues**: Similar a Terragrunt, Atlantis o herramientas CI/CD personalizadas

### Preparación para Aurora

Para que el cliente pueda usar este módulo con Aurora:

1. **Mantener módulos independientes**: Cada recurso debe estar en su propio módulo
2. **Variables bien documentadas**: Todas las variables deben tener descripciones claras
3. **Outputs explícitos**: Definir todos los outputs que puedan necesitarse
4. **Versionado**: Usar tags de git para versionar los módulos

### Ejemplo de uso con Aurora (probable estructura YAML):

```yaml
# aurora.yaml o similar
infrastructure:
  - module: vpc-service-perimeter
    version: v1.0.0
    source: git::https://your-repo.git//modules/vpc-service-perimeter
    inputs:
      organization_id: "123456789"
      parent_id: "organizations/123456789"
      policy_name: "production_policy"
      projects:
        - thomas-alberto-sandbox1
        - production-project-id
      restricted_services:
        - bigquery.googleapis.com
        - storage.googleapis.com
```

## Limitaciones Conocidas

- Los cambios en Access Context Manager pueden tardar hasta 30 minutos en propagarse
- Si falla el primer `terraform apply`, espera 15 segundos y vuelve a ejecutarlo

## Notas Importantes

- Este es un módulo de sandbox para pruebas
- Una vez validado, se entregará al cliente para gestión con Aurora
- El cliente gestionará los despliegues mediante archivos YAML
