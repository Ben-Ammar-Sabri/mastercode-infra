variable "domain" {
  description = "Domaine de la démo (acheté chez un registrar externe, délégué à Route 53)."
  type        = string
  # PROVISOIRE : remplacé par le vrai domaine après l'achat (brique 19c).
  default = "demo.example.com"
}
