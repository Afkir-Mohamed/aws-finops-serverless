provider "aws" {
  region = "eu-central-1"
}

module "organisations" {
  source = "../../modules/organisations"
}

output "organization_id" {
  value = module.organisations.organization_id
}
