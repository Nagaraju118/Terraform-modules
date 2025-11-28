variable "name_prefix" { type = string }
variable "environment" { type = string }
variable "sns_topic_arn" { type = string }

variable "alb_arn" { type = string }
variable "asg_name" { type = string }

variable "rds_identifier" { type = string }

variable "tags" {
  type = map(string)
}
