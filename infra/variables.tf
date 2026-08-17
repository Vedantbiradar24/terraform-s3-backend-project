variable "aws_region" {
  default = "us-east-2"
}

variable "project_name" {
  default = "terraform-iac-project"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  default = "10.0.1.0/24"
}

variable "ami_id" {
  description = "AMI ID for us-east-2 region"
  default     = "ami-0c803b171269e2d72"  # Amazon Linux 2023, us-east-2 — verify current one
}

variable "instance_type" {
  default = "t3.micro"
}

variable "my_ip" {
  description = "Your IP address for SSH access (CIDR format)"
  type        = string
}