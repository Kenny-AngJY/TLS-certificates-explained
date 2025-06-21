variable "region" {
  type    = string
  default = "ap-southeast-1"
}

variable "create_vpc" {
  description = "Choose whether to create a new VPC."
  type        = bool
  default     = true
}

variable "vpc_id" {
  description = "If create_vpc is false, define your own vpc_id."
  type        = string
  default     = ""
}

variable "ami_id" {
  description = "AMI ID to use for the EC2 instances."
  type        = string
  default     = "ami-0435fcf800fb5418d"
}

variable "list_of_public_subnet_ids" {
  description = "If create_vpc is false, define your own public subnet_ids."
  type        = list(string)
  default     = []
}

variable "list_of_private_subnet_ids" {
  description = "If create_vpc is false, define your own private subnet_ids."
  type        = list(string)
  default     = []
}

variable "create_https_listener" {
  description = "Choose whether to create the HTTPS Listener on ALB."
  type        = bool
  default     = true
}

variable "certificate_arn" {
  description = "ARN of the ACM certificate to use for the HTTPS Listener."
  type        = string
  default     = ""
}

variable "enabled_https_traffic_to_EC2" {
  description = "Choose whether to enable HTTPS traffic to EC2 instances."
  type        = bool
  default     = false
}