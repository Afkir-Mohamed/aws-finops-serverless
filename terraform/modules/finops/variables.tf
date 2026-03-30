variable "alert_email" {
  description = "Email address to receive cost alerts"
  type        = string
}

variable "alert_threshold" {
  description = "USD amount that triggers a cost alert"
  type        = string
  default     = "10.0"
}

variable "monthly_budget_usd" {
  description = "Monthly budget cap in USD"
  type        = string
  default     = "5"
}

variable "cost_reporter_zip" {
  description = "Path to cost reporter Lambda zip"
  type        = string
}
