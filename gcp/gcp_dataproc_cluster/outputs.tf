output "name" {
  value = google_dataproc_cluster.default.name
}

output "master_instances" {
  value = try(google_dataproc_cluster.default.cluster_config.0.master_config.0.instance_names, [])
}

output "worker_instances" {
  value = try(google_dataproc_cluster.default.cluster_config.0.worker_config.0.instance_names, [])
}

output "preemptible_instances" {
  value = try(google_dataproc_cluster.default.cluster_config.0.preemptible_worker_config.0.instance_names, [])
}
