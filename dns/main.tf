# Stack PERMANENTE (comme guardrails) : le domaine pointe vers cette zone, et
# le certificat doit être prêt avant chaque session.

# Zone DNS du domaine (acheté chez un registrar externe : le plan gratuit
# d'AWS n'autorise pas l'achat dans Route 53). Ses 4 serveurs de noms
# (sortie name_servers) sont à saisir chez le registrar. Jamais supprimée :
# recréée, elle aurait d'autres serveurs de noms et le domaine ne pointerait
# plus dessus.
resource "aws_route53_zone" "main" {
  name    = var.domain
  comment = "MasterCode demo (managed by Terraform, stack dns)"

  lifecycle {
    prevent_destroy = true
  }
}

# Seule Amazon peut émettre un certificat pour ce domaine.
resource "aws_route53_record" "caa" {
  zone_id = aws_route53_zone.main.zone_id
  name    = var.domain
  type    = "CAA"
  ttl     = 3600
  records = [
    "0 issue \"amazon.com\"",
    "0 issuewild \"amazon.com\"",
  ]
}

# Certificat de l'ALB (même région), découvert par le contrôleur d'après les
# noms d'hôte des Ingress. Renouvelé automatiquement par ACM tant que
# l'enregistrement de validation existe.
resource "aws_acm_certificate" "main" {
  domain_name               = var.domain
  subject_alternative_names = ["*.${var.domain}"]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [aws_route53_record.caa]
}

# Un enregistrement de validation par nom du certificat (clé connue avant
# l'apply). Le domaine et *.domaine demandent le MÊME enregistrement :
# allow_overwrite évite le conflit.
resource "aws_route53_record" "validation" {
  for_each = {
    for o in aws_acm_certificate.main.domain_validation_options : o.domain_name => o
  }

  zone_id         = aws_route53_zone.main.zone_id
  name            = each.value.resource_record_name
  type            = each.value.resource_record_type
  ttl             = 300
  records         = [each.value.resource_record_value]
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "main" {
  certificate_arn         = aws_acm_certificate.main.arn
  validation_record_fqdns = [for r in aws_route53_record.validation : r.fqdn]
}
