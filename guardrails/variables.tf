variable "alert_email" {
  description = "Adresse qui reçoit les alertes de budget."
  type        = string
}

variable "alert_thresholds_usd" {
  description = "Seuils (USD, coût réel du mois) qui déclenchent un e-mail."
  type        = list(number)
  default     = [10, 25, 50]
}
