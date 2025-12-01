variable "domain_name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "rds_endpoint" {
  type    = string
  default = ""
}

variable "redis_endpoint" {
  type    = string
  default = ""
}

variable "app_endpoint" {
  type    = string
  default = ""
}

variable "db_record_name" {
  type    = string
  default = "db"
}

variable "redis_record_name" {
  type    = string
  default = "redis"
}

variable "app_record_name" {
  type    = string
  default = "app"
}

variable "create_db_record" {
  type    = bool
  default = true
}

variable "create_redis_record" {
  type    = bool
  default = true
}

variable "create_app_record" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
