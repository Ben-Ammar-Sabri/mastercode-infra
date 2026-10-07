# Stack PERMANENTE (comme guardrails) : le domaine pointe vers cette zone, et
# le certificat doit être prêt avant chaque session.

# Zone créée par Route 53 à l'achat du domaine : lue, pas gérée (un destroy
# ne doit jamais la supprimer).
data "aws_route53_zone" "main" {
  name = var.domain
}

# Seule Amazon peut émettre un certificat pour ce domaine.
resource "aws_route53_record" "caa" {
  zone_id = data.aws_route53_zone.main.zone_id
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

# Le domaine et *.domaine partagent le même enregistrement de validation.
resource "aws_route53_record" "validation" {
  for_each = {
    for o in aws_acm_certificate.main.domain_validation_options : o.resource_record_name => o...
  }

  zone_id         = data.aws_route53_zone.main.zone_id
  name            = each.key
  type            = each.value[0].resource_record_type
  ttl             = 300
  records         = [each.value[0].resource_record_value]
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "main" {
  certificate_arn         = aws_acm_certificate.main.arn
  validation_record_fqdns = [for r in aws_route53_record.validation : r.fqdn]
}
