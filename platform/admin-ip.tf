# IP publique de la machine qui lance Terraform (ton PC, et donc aussi Jenkins).
data "http" "my_ip" {
  url = "https://checkip.amazonaws.com"
}

locals {
  admin_cidrs = length(var.admin_cidrs) > 0 ? var.admin_cidrs : ["${chomp(data.http.my_ip.response_body)}/32"]
}
