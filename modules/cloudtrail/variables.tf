variable "name_prefix" {
  type = string
}

variable "environment" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "logging_bucket_name" {
  type = string
}
