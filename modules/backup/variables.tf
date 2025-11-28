variable "name_prefix" { type = string }
variable "environment" { type = string }
variable "tags" { type = map(string) }

variable "resource_arn_list" {
  type = list(string)
  description = "ARNs of resources to be backed up (RDS, EC2, etc.)"
}
