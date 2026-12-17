locals {
  name = var.environment == "prod" ? "tasklist" : "tasklist-${var.environment}"
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name                    = "${local.name}-vpc"
  cidr                    = var.vpc_cidr
  azs                     = ["${var.region}a"]
  public_subnets          = [var.subnet_cidr]
  map_public_ip_on_launch = true
}

resource "aws_security_group" "app" {
  name   = "${local.name}-sg"
  vpc_id = module.vpc.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allow_ip]
  }

  ingress {
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = [var.allow_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_key_pair" "main" {
  key_name   = "${local.name}-key"
  public_key = file(pathexpand(var.ssh_public_key_path))
}

data "aws_ami" "linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = [var.ami_name]
  }
}

resource "aws_instance" "app" {
  ami                    = data.aws_ami.linux.id
  instance_type          = var.instance_type
  subnet_id              = module.vpc.public_subnets[0]
  vpc_security_group_ids = [aws_security_group.app.id]
  key_name               = aws_key_pair.main.key_name

  root_block_device {
    volume_size = var.volume_size
  }

  user_data = replace(templatefile("${path.module}/startup.sh.tftpl", {
    app_port    = var.app_port
    node_port   = var.node_port
    repository  = var.repository
    environment = var.environment
  }), "\r\n", "\n")
  user_data_replace_on_change = true

  tags = { Name = "${local.name}-ec2" }
}
