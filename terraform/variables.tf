variable "region" {
  type    = string
  default = "eu-north-1"
}

variable "allow_ip" {
  type = string
}

variable "app_port" {
  type    = number
  default = 3000
}

variable "node_port" {
  type    = number
  default = 30000
}

variable "repository" {
  description = "repo flux syncs from"
  type        = string
  default     = "vysnezil/TaskList"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "instance_type" {
  type    = string
  default = "c7i-flex.large"
}

variable "ami_name" {
  type    = string
  default = "al2023-ami-2023.*-x86_64"
}
