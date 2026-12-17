module "tasklist" {
  source = "../../modules/tasklist"

  environment         = "dev"
  allow_ip            = var.allow_ip
  ssh_public_key_path = var.ssh_public_key_path

  vpc_cidr    = "10.1.0.0/16"
  subnet_cidr = "10.1.1.0/24"
  volume_size = 20
}
