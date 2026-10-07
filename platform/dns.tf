# Zone DNS de la stack permanente dns/ (lue dans son state).
data "terraform_remote_state" "dns" {
  backend = "s3"
  config = {
    bucket = "mastercode-tfstate-503716191272"
    key    = "dns/terraform.tfstate"
    region = "eu-west-3"
  }
}
