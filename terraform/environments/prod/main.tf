module "tasklist" {
  source = "../../modules/tasklist"

  environment         = "prod"
  allow_ip            = var.allow_ip
  ssh_public_key_path = var.ssh_public_key_path
}
