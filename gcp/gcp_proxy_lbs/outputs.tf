output "lb_ip_address" {
  value = var.create_address ? module.lb_ip_address.0.address : var.fwd_rule_ip_address
}
