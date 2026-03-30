provider "aws" {
  region = "eu-central-1"
}

module "organisations" {
  source = "../../modules/organisations"
}

module "serverless" {
  source          = "../../modules/serverless"
  environment     = "dev"
  lambda_zip_path = "${path.module}/../../../lambda/event-processor/function.zip"
}

module "finops" {
  source             = "../../modules/finops"
  alert_email        = var.alert_email
  alert_threshold    = "10.0"
  monthly_budget_usd = "5"
  cost_reporter_zip  = "${path.module}/../../../lambda/cost-reporter/function.zip"
}

module "observability" {
  source          = "../../modules/observability"
  public_key_path = "~/.ssh/finops-grafana.pub"
}

output "organization_id"          { value = module.organisations.organization_id }
output "sns_topic_arn"            { value = module.serverless.sns_topic_arn }
output "sqs_queue_url"            { value = module.serverless.sqs_queue_url }
output "dynamodb_table_name"      { value = module.serverless.dynamodb_table_name }
output "lambda_function_name"     { value = module.serverless.lambda_function_name }
output "alerts_topic_arn"         { value = module.finops.alerts_topic_arn }
output "cost_reporter_function"   { value = module.finops.cost_reporter_function_name }
output "budget_name"              { value = module.finops.budget_name }
output "grafana_url"              { value = module.observability.grafana_url }
output "ssh_command"              { value = module.observability.ssh_command }
