variable "org_id" {
  description = "The Apigee Organization associated with the Apigee environment group, in the format organizations/{{org_name}}"
  type        = string
}

variable "env_ids" {
  description = "Apigee environment IDs in the format 'organizations/{{org_name}}/environments/{{env_name}}'"
  type        = list(string)
  default     = []
}

variable "name" {
  description = "Name of the environment group"
  type        = string
}

variable "hostnames" {
  description = "List of hostnames of the environment group"
  type        = list(string)
  default     = []
}
