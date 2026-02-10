output "id" {
  value = module.psc_endpoint.id
}

output "ip_address_id" {
  value = module.psc_endpoint.ip_address
}

output "ip_address_cidr" {
  value = var.create_address ? module.psc_ip_address[0].address : null
}
