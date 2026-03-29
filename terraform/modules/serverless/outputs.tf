output "sns_topic_arn" {
  value = aws_sns_topic.events.arn
}

output "sqs_queue_url" {
  value = aws_sqs_queue.events.id
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.events.name
}

output "lambda_function_name" {
  value = aws_lambda_function.event_processor.function_name
}
