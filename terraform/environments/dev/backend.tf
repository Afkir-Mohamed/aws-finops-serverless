terraform {
  backend "s3" {
    bucket         = "tfstate-finops-627327986089"
    key            = "organisations/terraform.tfstate"
    region         = "eu-central-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}
