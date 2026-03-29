variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "lambda_zip_path" {
  description = "Path to the Lambda deployment zip"
  type        = string
}
