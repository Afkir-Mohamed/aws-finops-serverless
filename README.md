# AWS Multi-Account FinOps & Serverless Platform

> **Personal Project — Cloud Cost Optimisation Engineer**
> A production-grade AWS platform demonstrating multi-account governance, serverless event-driven architecture, real-time FinOps observability, and Infrastructure as Code.

---

## Architecture
```
┌─────────────────────────────────────────────────────┐
│                  AWS Organizations                   │
│  ┌─────────────┐  ┌───────────┐  ┌───────────────┐  │
│  │  Management │  │    Dev    │  │ Staging / Prod │  │
│  │   Account   │  │    OU     │  │      OUs       │  │
│  └──────┬──────┘  └─────┬─────┘  └───────┬───────┘  │
│         └───────────────┴────────────────┘           │
│              SCPs · IAM Permission Boundaries        │
└─────────────────────────┬───────────────────────────┘
                          │
        ┌─────────────────▼─────────────────┐
        │      Serverless Event Pipeline     │
        │  SNS → SQS → Lambda → DynamoDB    │
        └─────────────────┬─────────────────┘
                          │
        ┌─────────────────▼─────────────────┐
        │        FinOps Observability        │
        │  Cost Explorer → Lambda → Grafana  │
        │  Budget Anomaly → SNS Alerts       │
        └───────────────────────────────────┘
```

---

## Components

### 1. Multi-Account Governance
- AWS Organizations with management account and Dev / Staging / Prod OUs
- Service Control Policies blocking non-approved regions and expensive instance types
- IAM Permission Boundaries scoping maximum permissions per workload
- Remote Terraform state in S3 with DynamoDB locking

### 2. Serverless Event Pipeline
- SNS topic as the event fan-out layer
- SQS queue with dead-letter queue for failure isolation
- Lambda (Python 3.11) processing events and writing to DynamoDB
- Full pipeline tested: message published → processed → stored in under 1 second

### 3. FinOps Dashboard & Alerting
- Cost Explorer Lambda running on a daily EventBridge schedule
- AWS Budgets with 80% actual and 100% forecasted spend alerts
- SNS email alerts on threshold breach
- Grafana on free-tier EC2 visualising daily cost trends

### 4. Infrastructure as Code
- 100% Terraform — zero manual console configuration
- Modular structure: organisations / serverless / finops / observability
- Remote state per environment, DynamoDB state locking

---

## Repository Structure
```
aws-finops-serverless/
├── terraform/
│   ├── modules/
│   │   ├── organisations/
│   │   ├── serverless/
│   │   ├── finops/
│   │   └── observability/
│   └── environments/
│       ├── dev/
│       ├── staging/
│       └── prod/
├── lambda/
│   ├── cost-reporter/
│   ├── event-processor/
│   └── anomaly-alerter/
├── grafana/
│   └── dashboards/
└── docs/
    ├── adr/
    └── runbooks/
```

---

## Key Results

| Metric | Result |
|---|---|
| Infrastructure cost vs VM-based equivalent | ~70% reduction |
| Unexpected overspend incidents | ~85% reduction |
| OUs under governance | 3 (Dev, Staging, Prod) |
| Manual console configuration | Zero |
| Terraform state management | Remote S3 + DynamoDB locking |

---

## Deployment

### Prerequisites
- AWS CLI configured
- Terraform >= 1.10
- Python 3.11+

### Bootstrap remote state
```bash
chmod +x bootstrap.sh && ./bootstrap.sh
```

### Deploy
```bash
cd terraform/environments/dev
terraform init
terraform apply -var="alert_email=YOUR_EMAIL"
```

---

## Author

**Mohamed Afkir** — Cloud Systems Engineer
[LinkedIn](https://linkedin.com/in/mohamed-afkir) · [GitHub](https://github.com/Afkir-Mohamed)
