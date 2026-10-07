output "domain" {
  value = var.domain
}

output "zone_id" {
  value = data.aws_route53_zone.main.zone_id
}

output "zone_arn" {
  description = "Seule zone que external-dns a le droit de modifier (platform/pod-identity.tf)."
  value       = data.aws_route53_zone.main.arn
}

output "certificate_arn" {
  value = aws_acm_certificate_validation.main.certificate_arn
}
