output "alerts_topic_arn" {
  value = aws_sns_topic.alerts.arn
}

output "cost_reporter_function_name" {
  value = aws_lambda_function.cost_reporter.function_name
}

output "budget_name" {
  value = aws_budgets_budget.monthly.name
}
