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

output "organization_id" {
  value = module.organisations.organization_id
}

output "sns_topic_arn" {
  value = module.serverless.sns_topic_arn
}

output "sqs_queue_url" {
  value = module.serverless.sqs_queue_url
}

output "dynamodb_table_name" {
  value = module.serverless.dynamodb_table_name
}

output "lambda_function_name" {
  value = module.serverless.lambda_function_name
}
