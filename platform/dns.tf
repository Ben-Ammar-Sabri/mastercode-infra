# Zone DNS de la stack permanente dns/ (lue dans son state), en mode domaine
# seulement (var.use_domain).
data "terraform_remote_state" "dns" {
  count = var.use_domain ? 1 : 0

  backend = "s3"
  config = {
    bucket = "mastercode-tfstate-503716191272"
    key    = "dns/terraform.tfstate"
    region = "eu-west-3"
  }
}
