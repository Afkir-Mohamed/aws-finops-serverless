output "organization_id" {
  value = aws_organizations_organization.this.id
}

output "root_id" {
  value = aws_organizations_organization.this.roots[0].id
}

output "ou_dev_id" {
  value = aws_organizations_organizational_unit.dev.id
}

output "ou_staging_id" {
  value = aws_organizations_organizational_unit.staging.id
}

output "ou_prod_id" {
  value = aws_organizations_organizational_unit.prod.id
}
