# Budget mensuel : un e-mail à chaque seuil de coût réel dépassé, plus un
# avertissement si la prévision du mois dépasse le dernier seuil.
# Les crédits sont exclus : sinon le coût net reste à 0 $ tant qu'il en
# reste, et aucune alerte ne part jamais.
resource "aws_budgets_budget" "monthly" {
  name         = "mastercode-monthly"
  budget_type  = "COST"
  limit_amount = tostring(max(var.alert_thresholds_usd...))
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  cost_types {
    include_credit = false
    include_refund = false
  }

  dynamic "notification" {
    for_each = var.alert_thresholds_usd
    content {
      notification_type          = "ACTUAL"
      comparison_operator        = "GREATER_THAN"
      threshold                  = notification.value
      threshold_type             = "ABSOLUTE_VALUE"
      subscriber_email_addresses = [var.alert_email]
    }
  }

  notification {
    notification_type          = "FORECASTED"
    comparison_operator        = "GREATER_THAN"
    threshold                  = max(var.alert_thresholds_usd...)
    threshold_type             = "ABSOLUTE_VALUE"
    subscriber_email_addresses = [var.alert_email]
  }
}
