variable "name_prefix" {
  type = string
}

variable "environment" {
  type = string
}

variable "parameters" {
  description = "Map of SSM parameters to create"
  type = map(object({
    type        = string       # String / SecureString
    value       = string
    description = optional(string)
    tier        = optional(string, "Standard")
  }))
}

variable "tags" {
  type    = map(string)
  default = {}
}
