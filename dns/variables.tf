variable "domain" {
  description = "Domaine de la démo, acheté dans Route 53 (zone hébergée créée par l'achat)."
  type        = string
  # PROVISOIRE : remplacé par le vrai domaine après l'achat (brique 19c).
  default = "demo.example.com"
}
