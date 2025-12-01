variable "name" {}
variable "environment" {}

variable "private_subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "node_type" {
  default = "cache.t3.micro"
}

variable "cluster_nodes" {
  default = 2
}

variable "tags" {
  type = map(string)
}
