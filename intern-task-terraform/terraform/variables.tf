
variable "region" {
  description = "AWS region where resources will be configured"
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Amazon Machine Image ID"
  type        = string
  default     = "ami-0abcdef1234567890"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "app_port" {
  description = "Port used by the application"
  type        = number
  default     = 8080
}

variable "ssh_cidr" {
  description = "Your IP range, like 203.0.113.5/32"
  type        = string

  validation {
    condition     = var.ssh_cidr != "0.0.0.0/0"
    error_message = "SSH must not be open to everyone (0.0.0.0/0)."
  }
}

variable "ssh_public_key" {
  description = "Public SSH key used to access the EC2 instance"
  type        = string
}
