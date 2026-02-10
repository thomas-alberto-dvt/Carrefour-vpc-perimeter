#######################################
# Required resource variables section #
#######################################

variable "project" {
  description = "GCP project name"
  type        = string
}

variable "region" {
  description = "GCP Region to deploy the cloud run service"
  type        = string
}

variable "name" {
  description = "The resource name of the workflow template"
  type        = string
}

variable "labels" {
  description = "The labels to associate with this template"
  type        = map(string)
  default     = {}
}

variable "parameters" {
  description = "Template parameters whose values are substituted into the template"
  type        = any
  default     = {}
}

variable "jobs" {
  description = "The Directed Acyclic Graph of Jobs to submit"
  type        = any

  # default = {
  #   step_id1 = object({
  #     labels                = map(string)   # map of string,  optional, default {}
  #     prerequisite_step_ids = list(string)  # list of string, optional, defaul null

  #     job_type              = string        # string, required, valid values are:  hadoop_job, hive_job, pig_job, presto_job, pyspark_job, spark_job, spark_r_job, spark_sql_job

  #     archive_uris          = list(string)  # list of string, optional, default null, only for following jobs: hadoop_job, pyspark_job, spark_job, spark_r_job
  #     args                  = list(string)  # list of string, optional, default null, only for following jobs: hadoop_job, pyspark_job, spark_job, spark_r_job
  #     file_uris             = list(string)  # list of string, optional, default null, only for following jobs: hadoop_job, pyspark_job, spark_job, spark_r_job
  #     jar_file_uris         = list(string)  # list of string, optional, default null, only for following jobs: hadoop_job, hive_job, pig_job, pyspark_job, spark_job, spark_sql_job
  #     driver_log_levels     = map(string)   # map of string,  optional, default null, only for following jobs: hadoop_job, pig_job, presto_job, pyspark_job, spark_job, spark_r_job
  #     main_class            = string        # string,         optional, default null, only for following jobs: hadoop_job, spark_job
  #     main_jar_file_uri     = string        # string,         optional, default null, only for following jobs: hadoop_job, spark_job
  #     properties            = map(string)   # map of string,  optional, default null, only for following jobs: hadoop_job, hive_job, pig_job, presto_job, pyspark_job, spark_job, spark_r_job, spark_sql_job
  #     continue_on_failure   = bool          # map of string,  optional, default false, only for following jobs: hive_job, pig_job, presto_job
  #     query_file_uri        = string        # string,         optional, default null, only for following jobs: hive_job, pig_job, presto_job, spark_sql_job
  #     queries               = list(string)  # list of string, optional, default null, only for following jobs: hive_job, pig_job, presto_job, spark_sql_job
  #     script_variables      = map(string)   # map of string,  optional, default null, only for following jobs: hive_job, pig_job, spark_sql_job
  #     client_tags           = list(string)  # list of string, optional, default null, only for following jobs: presto_job
  #     output_format         = string        # string,         optional, default null, only for following jobs: presto_job
  #     main_python_file_uri  = string        # string,         optional, default null, only for following jobs: pyspark_job
  #     python_file_uris      = string        # string,         optional, default null, only for following jobs: pyspark_job
  #     main_r_file_uri       = string        # string,         optional, default null, only for following jobs: spark_r_job
  #   })
  # }
}

variable "managed_cluster" {
  description = "Set to true to create an efimeral manged cluster to the job execution"
  type        = bool
  default     = false
}

variable "cluster_labels" {
  description = "The static cluster labels to select one. Cluster must have all labels to match"
  type        = map(string)
  default     = {}
}

##########################################
# Optional GCE cluster variables section #
##########################################
variable "temp_bucket" {
  description = "The Cloud Storage temp bucket used to store ephemeral cluster and jobs data, such as Spark and MapReduce history files"
  type        = string
  default     = ""
}

variable "staging_bucket" {
  description = "The Cloud Storage staging bucket used to store ephemeral cluster and jobs data, such as Spark and MapReduce history files"
  type        = string
  default     = ""
}

variable "network" {
  description = "The name or self_link of the Google Compute Engine network to the cluster will be part of"
  type        = string
  default     = ""
}

variable "subnetwork" {
  description = "The name or self_link of the Google Compute Engine subnetwork the cluster will be part of"
  type        = string
  default     = ""
}

variable "gce_cluster_config" {
  description = "Common config settings for resources of Google Compute Engine cluster instances, applicable to all instances in the cluster"
  type        = any
  default     = {}

  # default = object({
  #   zone                   = string       # optional
  #   service_account        = string       # optional
  #   service_account_scopes = list(string) # optional, default []
  #   tags                   = list(string) # optional, default []
  #   internal_ip_only       = bool         # optional, default true
  #   metadata               = map(string)  # optional, default {}
  #   node_group_uri         = string       # optional
  #   reservation_affinity = object({
  #     consume_reservation_type = string # optional
  #     key                      = string # optional
  #     values                   = string # optional
  #   })
  #   shielded_instance_config = object({
  #     enable_secure_boot          = bool # optional, default false
  #     enable_vtpm                 = bool # optional, default false
  #     enable_integrity_monitoring = bool # optional, default false
  #   })
  # })
}

variable "master_config" {
  description = "Object that defines the master nodes configuration"
  type        = any
  default     = {}

  # default = object({
  #   num_instances     = number # optional, default 1
  #   machine_type      = string # optional
  #   min_cpu_platform  = string # optional
  #   image_uri         = string # optional
  #   boot_disk_type    = string # optional, default pd-standard
  #   boot_disk_size_gb = number # optional, default 500
  #   num_local_ssds    = number # optional, default 0
  #   accelerators = list(object({
  #     accelerator_type  = string # required
  #     accelerator_count = number # required
  #   }))
  # })
}

variable "worker_config" {
  description = "The Google Compute Engine config settings for the master/worker instances in a cluster"
  type        = any
  default     = {}

  # default = object({
  #   num_instances     = number # optional, default 1
  #   machine_type      = string # optional
  #   min_cpu_platform  = string # optional
  #   image_uri         = string # optional
  #   boot_disk_type    = string # optional, default pd-standard
  #   boot_disk_size_gb = number # optional, default 500
  #   num_local_ssds    = number # optional, default 0
  #   accelerators = list(object({
  #     accelerator_type  = string # required
  #     accelerator_count = number # required
  #   }))
  # })
}

variable "software_config" {
  description = "value"
  type        = any
  default     = {}

  # default = object({
  #   image_version       = string       # optional
  #   override_properties = map(string)  # optional, default {}
  #   optional_components = list(string) # optional, default []
  # })
}

variable "kerberos_config" {
  description = "Kerberos related configuration"
  type        = any
  default     = {}

  # default = object({
  #   cross_realm_trust_admin_server        = string # optional
  #   cross_realm_trust_kdc                 = string # optional
  #   cross_realm_trust_realm               = string # optional
  #   cross_realm_trust_shared_password_uri = string # optional
  #   enable_kerberos                       = bool # optional
  #   kdc_db_key_uri                        = string # optional
  #   key_password_uri                      = string # optional
  #   keystore_uri                          = string # optional
  #   keystore_password_uri                 = string # optional
  #   kms_key_uri                           = string # optional
  #   realm                                 = string # optional
  #   root_principal_password_uri           = string # optional
  #   tgt_lifetime_hours                    = number # optional
  #   truststore_password_uri               = string # optional
  #   truststore_uri                        = string # optional
  # })
}

variable "autoscaling_policy" {
  description = "The autoscaling policy config associated with the cluster."
  type        = string
  default     = ""
}

variable "initialization_action" {
  description = "value"
  type        = any
  default     = []

  # default = list(object({
  #   script      = string # optional
  #   timeout_sec = number # optional, default 300
  # }))
}

variable "kms_key_name" {
  description = "The Cloud KMS key name to use for PD disk encryption for all instances in the cluster"
  type        = string
  default     = ""
}

variable "lifecycle_config" {
  description = "value"
  type        = any
  default     = {}

  # default = object({
  #   idle_delete_ttl  = string # optional
  #   auto_delete_time = string # optional    
  # })
}

variable "enable_http_port_access" {
  description = "The flag to enable http access to specific ports on the cluster from external sources (aka Component Gateway)"
  type        = bool
  default     = false
}
