
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-southeast-2"
}

variable "key_name" {
  description = "Existing EC2 key pair"
  type        = string
  default     = "deeva"
}

variable "control_sg_id" {
  description = "Security group ID attached to the control EC2"
  type        = string
}

variable "my_ip" {
  description = "Public IPv4 address of your laptop in CIDR format"
  type        = string
}

variable "instance_type" {
  description = "Managed EC2 instance type"
  type        = string
  default     = "m7i-flex.large"
}

variable "root_volume_size" {
  description = "Managed EC2 root EBS volume size in GB"
  type        = number
  default     = 60
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "devops-taskboard"
}
