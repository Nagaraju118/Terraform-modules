variable "name_prefix" {
  type        = string
  description = "Name prefix (project/service)"
}

variable "environment" {
  type        = string
  description = "Environment (prod/dr/dev)"
}

variable "tags" {
  type    = map(string)
  default = {}
  description = "Tags to apply"
}

variable "image_scanning_configuration" {
  type = object({
    scan_on_push = bool
  })
  default = {
    scan_on_push = true
  }
}

variable "encryption_enabled" {
  type    = bool
  default = true
}
