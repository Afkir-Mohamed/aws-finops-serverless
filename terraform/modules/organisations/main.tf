resource "aws_organizations_organization" "this" {
  aws_service_access_principals = [
    "cloudtrail.amazonaws.com",
    "config.amazonaws.com",
    "sso.amazonaws.com"
  ]
  feature_set          = "ALL"
  enabled_policy_types = ["SERVICE_CONTROL_POLICY"]
}

resource "aws_organizations_organizational_unit" "workloads" {
  name      = "Workloads"
  parent_id = aws_organizations_organization.this.roots[0].id
}

resource "aws_organizations_organizational_unit" "dev" {
  name      = "Dev"
  parent_id = aws_organizations_organizational_unit.workloads.id
}

resource "aws_organizations_organizational_unit" "staging" {
  name      = "Staging"
  parent_id = aws_organizations_organizational_unit.workloads.id
}

resource "aws_organizations_organizational_unit" "prod" {
  name      = "Prod"
  parent_id = aws_organizations_organizational_unit.workloads.id
}

resource "aws_organizations_policy" "deny_expensive_services" {
  name        = "DenyExpensiveServices"
  description = "Blocks services outside free tier scope"
  type        = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyExpensiveEC2"
        Effect   = "Deny"
        Action   = ["ec2:RunInstances"]
        Resource = "*"
        Condition = {
          StringNotEquals = {
            "ec2:InstanceType" = ["t2.micro", "t3.micro"]
          }
        }
      },
      {
        Sid      = "DenyNonApprovedRegions"
        Effect   = "Deny"
        Action   = "*"
        Resource = "*"
        Condition = {
          StringNotEquals = {
            "aws:RequestedRegion" = ["eu-central-1"]
          }
        }
      }
    ]
  })
}

resource "aws_organizations_policy_attachment" "scp_to_workloads" {
  policy_id = aws_organizations_policy.deny_expensive_services.id
  target_id = aws_organizations_organizational_unit.workloads.id
}
