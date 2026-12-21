# CloudShop â€” AWS Three-Tier Architecture

An AWS three-tier cloud infrastructure project demonstrating Infrastructure as Code, secure networking, application deployment, identity management, automated testing, monitoring, scalability and resilience.

![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900)
![Terraform](https://img.shields.io/badge/IaC-Terraform-844FBA)
![Node.js](https://img.shields.io/badge/Backend-Node.js-339933)
![React](https://img.shields.io/badge/Frontend-React-61DAFB)
![GitHub Actions](https://img.shields.io/badge/CI-GitHub_Actions-2088FF)
![MySQL](https://img.shields.io/badge/Database-Aurora_MySQL-4479A1)

## 1. Project Overview

CloudShop is a hands-on cloud engineering portfolio project designed to demonstrate the implementation and operation of a secure, scalable three-tier application on Amazon Web Services.

The application provides a web interface through which authenticated users can create, retrieve and delete transaction records stored in an Aurora MySQL database.

The project extends beyond basic infrastructure provisioning by incorporating security controls, database credential management, automated testing, monitoring, resilience experiments and continuous integration.

**Project objectives**

- Provision AWS infrastructure using Terraform.
- Implement network isolation across application tiers.
- Distribute application infrastructure across two Availability Zones.
- Implement authentication and multi-factor authentication.
- Apply least-privilege access controls.
- Secure database credentials using AWS Secrets Manager.
- Implement application scaling and automated instance replacement.
- Monitor infrastructure health using CloudWatch and SNS.
- Automate configuration validation and application testing using GitHub Actions.
- Manage infrastructure operating costs.

## 2. Architecture
[View the detailed AWS architecture diagram](docs/architecture.md)

[View deployment evidence and screenshots](docs/deployment-evidence.md)
The infrastructure is deployed in the AWS London region (`eu-west-2`).

The architecture consists of three application tiers distributed across two Availability Zones within a custom Virtual Private Cloud.

### Request flow

```text
User
  |
Route 53 Public DNS
  |
AWS WAF / Public Application Load Balancer
  |
Amazon Cognito Authentication
  |
Private Web Tier â€” React / Nginx
  |
Internal Application Load Balancer
  |
Private Application Tier â€” Node.js / Express
  |
Private Database Tier â€” Aurora MySQL Serverless v2
```

Amazon Cognito provides authentication through the public Application Load Balancer. AWS Certificate Manager provides the TLS certificate used by the HTTPS listener.

The application retrieves database credentials through a private Secrets Manager interface VPC endpoint.

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure platform |
| Terraform | Infrastructure as Code |
| Amazon VPC | Network isolation |
| Amazon EC2 | Web and application compute |
| Application Load Balancer | Traffic distribution and health checks |
| EC2 Auto Scaling | Scaling and instance replacement |
| Amazon Aurora Serverless v2 | Relational database |
| Amazon Route 53 | Public and private DNS |
| AWS Certificate Manager | TLS certificate management |
| Amazon Cognito | User authentication and MFA |
| AWS Secrets Manager | Database credential management |
| AWS IAM | Identity and access management |
| AWS WAF | Web application traffic inspection |
| Amazon CloudWatch | Infrastructure monitoring |
| Amazon SNS | Monitoring notifications |
| EC2 Instance Connect Endpoint | Private administrative access |
| React | Frontend application |
| Nginx | Web server and reverse proxy |
| Node.js / Express | Backend REST API |
| MySQL | Relational data storage |
| GitHub Actions | Continuous Integration |
| Python | Database user provisioning |

## 4. Network Architecture

The project uses a custom VPC with the CIDR block `10.20.0.0/16`.

Eight subnets are distributed across two Availability Zones.

| Subnet category | Quantity | Purpose |
|---|---:|---|
| Public | 2 | Internet-facing Application Load Balancer |
| Private web | 2 | React and Nginx instances |
| Private application | 2 | Node.js application instances and private service access |
| Private database | 2 | Aurora database subnet group |

Only the public load balancer is intended to receive inbound application traffic from the internet.

Web and application instances operate in private subnets without public IP addresses.

The infrastructure avoids a NAT Gateway by using prebuilt Amazon Machine Images and private service connectivity where required.

### Security group traffic flow

| Source | Destination | Port |
|---|---|---:|
| Approved public IPv4 CIDR | Public ALB | 443 |
| Approved public IPv4 CIDR | Public ALB â€” HTTPS redirect | 80 |
| Public ALB | Web tier | 80 |
| Web tier | Internal ALB | 80 |
| Internal ALB | Application tier | 3000 |
| Application tier | Aurora database | 3306 |
| Application tier | Secrets Manager endpoint | 443 |
| EC2 Instance Connect Endpoint | Application tier | 22 |

Security group references are used to restrict communication between infrastructure components.

## 5. Infrastructure as Code

Terraform manages the AWS infrastructure through two separate root configurations.

### Main infrastructure

The main Terraform configuration manages:

- VPC, subnets and route tables.
- Internet Gateway.
- Security groups and traffic rules.
- Public and internal Application Load Balancers.
- Target groups and listeners.
- EC2 launch templates and Auto Scaling Groups.
- Aurora Serverless v2.
- IAM roles and instance profiles.
- Secrets Manager application credential resource.
- Interface VPC endpoint.
- Private DNS and application DNS records.
- CloudWatch alarms and SNS notifications.
- AWS WAF.
- EC2 Instance Connect Endpoint.

### Persistent infrastructure

The `persistent/` configuration manages resources intended to remain available independently of the main application infrastructure:

- Public Route 53 hosted zone.
- ACM certificate and DNS validation.
- Cognito user pool.
- Cognito application client.
- Cognito hosted authentication domain.

The main configuration references persistent infrastructure outputs through Terraform remote-state data using a local state backend.

Terraform state files are deliberately excluded from version control.

## 6. Security Implementation

### Network security

- Private web, application and database subnets.
- Security group isolation between infrastructure tiers.
- Restricted public access using an approved IPv4 CIDR.
- Restricted default VPC security group.
- Private access to Secrets Manager.
- Private administrative connectivity through EC2 Instance Connect Endpoint.

### Authentication and transport security

- Amazon Cognito user authentication.
- Time-based one-time password multi-factor authentication.
- HTTPS using an ACM-managed certificate.
- HTTP-to-HTTPS redirection.
- HTTP Strict Transport Security.
- Application Load Balancer authentication sessions.
- Application logout functionality.

### Compute and access security

- IMDSv2 enforced on application launch templates.
- Dedicated IAM roles for web and application instances.
- Restricted application permissions for Secrets Manager access.
- Database credentials retrieved at runtime rather than embedded in application source code.
- Restricted database user permissions.
- TLS-protected database connections.

### Application security

- Parameterised SQL queries.
- Input validation.
- Origin-based CSRF protection for state-changing requests.
- Individual transaction deletion.
- Restricted JSON request size.

### AWS WAF

AWS WAF provides an additional web application security layer.

The configuration includes AWS-managed rule groups, rate-based monitoring and a custom blocking rule.

Managed rules and rate-based rules were configured in count mode during evaluation. The custom blocking rule was tested successfully.

## 7. Database and Credential Management

Amazon Aurora Serverless v2 provides the relational database layer.

The database is configured with:

- Private networking.
- Encryption at rest.
- TLS-protected connections.
- Deletion protection.
- Serverless capacity scaling.
- Automatic pause capability.
- AWS-managed master database credentials.

A separate application database user is provisioned using a Python utility.

The application user is restricted to the permissions required to retrieve, create and delete transaction records.

Application credentials are stored separately in AWS Secrets Manager.

The backend implements connection-pool management and credential refresh logic to recover from database authentication failures without automatically retrying potentially unsafe SQL operations.

Automatic rotation of the dedicated application secret is not configured.

## 8. Availability, Scaling and Resilience

The web and application tiers use EC2 Auto Scaling Groups distributed across two Availability Zones.

Each Auto Scaling Group is configured with:

| Setting | Value |
|---|---:|
| Minimum capacity | 1 |
| Initial desired capacity | 1 |
| Maximum capacity | 2 |
| Target CPU utilisation | 50% |

Application Load Balancer health checks support traffic routing and unhealthy instance replacement.

The infrastructure supports scaling across Availability Zones. However, the default desired capacity of one instance per tier is a cost-conscious configuration rather than a continuously redundant production configuration.

### Resilience experiments

The following experiments were performed during project development:

| Experiment | Observed result |
|---|---|
| Application instance termination | Auto Scaling launched a replacement instance |
| CPU load testing | Application tier scaled from one to two instances |
| Reduced CPU utilisation | Application tier scaled back to one instance |
| Multi-tier instance termination experiment | 58 of 60 sampled HTTP requests succeeded |
| Database credential refresh | Application recovered during credential-change testing |

The instance termination experiment produced a sampled request success rate of **96.67%**.

This result represents a controlled experiment, not a production availability SLA or proof of uninterrupted service.

The database uses a single Aurora writer. Database instance failover was not demonstrated.

## 9. Monitoring and Alerting

Amazon CloudWatch and Amazon SNS provide infrastructure monitoring and notification capabilities.

A baseline of 15 custom CloudWatch alarms was configured during active deployment.

Monitoring includes:

- EC2 Auto Scaling Group CPU utilisation.
- Application Load Balancer HTTP 5XX responses.
- Target HTTP 5XX responses.
- Healthy and unhealthy target counts.
- Auto Scaling capacity deficits.
- Aurora CPU utilisation.
- Aurora database connections.
- Aurora capacity utilisation.

SNS email notifications were tested during monitoring configuration.

## 10. Automated Testing

The backend uses the native Node.js test runner.

The automated test suite contains 24 tests:

| Test suite | Tests |
|---|---:|
| TransactionService | 13 |
| CSRF protection | 11 |
| Total | 24 |

The tests cover database service behaviour, connection management, credential refresh, error handling and rejection of unauthorised request origins.

Database dependencies are mocked during automated testing.

The tests do not require an active Aurora database or AWS credentials.

Run the tests locally:

```bash
cd application/app-tier
npm ci
npm test
```

## 11. Continuous Integration

GitHub Actions provides automated validation of infrastructure and application changes.

The CI workflow is defined in `.github/workflows/ci.yml`.

Four independent jobs execute:

| Job | Validation |
|---|---|
| Main Terraform | Formatting, provider initialisation and validation |
| Persistent Terraform | Formatting, provider initialisation and validation |
| Backend | Dependency installation and automated tests |
| Frontend | Dependency installation and production build |

The workflow executes on configured pushes, pull requests and manual triggers.

The pipeline does not authenticate to AWS or deploy infrastructure.

Local CI-equivalent checks were completed successfully. GitHub-hosted workflow results are available once the workflow has been published and executed.

## 12. Repository Structure

```text
cloudshop-aws-three-tier/
â”œâ”€â”€ .github/
â”‚   â””â”€â”€ workflows/
â”‚       â””â”€â”€ ci.yml
â”œâ”€â”€ application/
â”‚   â”œâ”€â”€ app-tier/
â”‚   â”‚   â”œâ”€â”€ index.js
â”‚   â”‚   â”œâ”€â”€ SecretsConfig.js
â”‚   â”‚   â”œâ”€â”€ TransactionService.js
â”‚   â”‚   â””â”€â”€ tests/
â”‚   â””â”€â”€ web-tier/
â”‚       â”œâ”€â”€ public/
â”‚       â””â”€â”€ src/
â”œâ”€â”€ bootstrap/
â”œâ”€â”€ docs/
â”‚   â””â”€â”€ screenshots/
â”œâ”€â”€ persistent/
â”œâ”€â”€ scripts/
â”‚   â””â”€â”€ provision_database_user.py
â”œâ”€â”€ .gitignore
â”œâ”€â”€ .terraform.lock.hcl
â”œâ”€â”€ terraform.tfvars.example
â”œâ”€â”€ variables.tf
â”œâ”€â”€ providers.tf
â”œâ”€â”€ vpc.tf
â”œâ”€â”€ subnets.tf
â”œâ”€â”€ database.tf
â”œâ”€â”€ autoscaling.tf
â”œâ”€â”€ launch_templates.tf
â”œâ”€â”€ monitoring.tf
â”œâ”€â”€ waf.tf
â””â”€â”€ README.md
```

## 13. Deployment Prerequisites

The project was developed and tested using:

- Terraform 1.16.6.
- Terraform AWS provider 6.72.0.
- Node.js 24.
- AWS CLI.
- Python.
- An AWS account with appropriate provisioning permissions.
- A registered domain name.
- Custom Amazon Machine Images for the web and application tiers.

### Configure input variables

Create a local Terraform variables file using the provided example:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Configure:

```hcl
monitoring_email   = "your-email@example.com"
public_access_cidr = "203.0.113.10/32"
```

Replace the example values with your own email address and trusted public IPv4 CIDR.

Never commit actual Terraform state files or sensitive configuration values.

### Validate the Terraform configuration

```bash
terraform init -backend=false
terraform fmt -check
terraform validate
```

Validate the persistent configuration separately:

```bash
terraform -chdir=persistent init -backend=false
terraform -chdir=persistent fmt -check
terraform -chdir=persistent validate
```

### Deployment considerations

This repository documents an implemented AWS environment rather than a fully portable, one-command deployment.

Before deploying into another AWS account:

1. Review and adapt account-specific configuration.
2. Configure your domain and DNS delegation.
3. Build compatible web and application AMIs.
4. Update launch template AMI references.
5. Adapt Cognito authentication and logout configuration.
6. Provision the persistent infrastructure.
7. Provision the required database schema and restricted application database user.
8. Review the Terraform execution plan before deployment.

The database provisioning utility requires appropriate AWS permissions and secure database connectivity.

## 14. Cost Management

The project uses several cost-conscious infrastructure decisions:

- Aurora Serverless v2 capacity scaling and automatic pause.
- Small EC2 instance capacity.
- Minimum Auto Scaling Group capacity of one instance per tier.
- No NAT Gateway.
- Selective removal of active application infrastructure when not required.
- Separation of persistent and temporary application resources.

The active application infrastructure was shut down after final deployment testing.

Retained resources, including database storage, snapshots, AMIs, hosted zones and Secrets Manager secrets, may continue to incur charges.

Aurora clusters that are manually stopped can automatically restart after the AWS-supported stop period.

## 15. Project Limitations

This project is an educational cloud engineering implementation rather than a production-certified platform.

Current limitations include:

- A single Aurora writer without demonstrated database failover.
- Cost-conscious minimum compute capacity.
- Local Terraform state rather than a shared remote state backend.
- Account-specific AMI and domain configuration.
- CI validation without automated infrastructure deployment.
- No automated rotation of the dedicated application database secret.
- Shared transaction data without per-user record ownership.
- AWS-managed WAF rules evaluated in count mode.
- Limited-duration resilience experiments rather than long-term availability measurement.

These limitations provide opportunities for future development without misrepresenting the current implementation.

## 16. Key Engineering Lessons

This project provided practical experience in:

- Designing isolated multi-tier cloud networks.
- Managing infrastructure dependencies with Terraform.
- Integrating application authentication with load balancers.
- Applying least-privilege IAM and database permissions.
- Managing application credentials securely.
- Building reusable machine images.
- Troubleshooting database connectivity and authentication.
- Implementing Auto Scaling and health-based instance replacement.
- Evaluating infrastructure resilience through controlled experiments.
- Monitoring cloud resources and managing operating costs.
- Automating infrastructure and application validation.

## 17. Application Attribution

CloudShop incorporates and adapts the demonstration application
from the official AWS Three Tier Web Architecture Workshop.

Original repository:
https://github.com/aws-samples/aws-three-tier-web-architecture-workshop

The upstream workshop is distributed under the MIT No Attribution
(MIT-0) licence.

The original AWS licence is preserved in the repository:
[Upstream Licence](LICENSE).

CloudShop's original engineering contributions, for which the
author holds the necessary licensing rights, are released under
the MIT licence.

Copyright (c) 2026 Caleb Kanu.

See [CloudShop MIT Licence](LICENSE-MIT).

The MIT licence applies to original CloudShop contributions
and does not replace the licences applicable to upstream
material or third-party dependencies.


The backend package retains its original ISC licence metadata
and upstream repository reference, as verified against the
official AWS workshop application.

CloudShop extends the demonstration application through
independent infrastructure automation, application integration,
security enhancements, monitoring, automated testing and
continuous integration.

For detailed attribution and engineering contributions, see:
[Attribution and Third-Party Notice](NOTICE.md).

Third-party dependencies remain subject to their respective
licensing terms.

CloudShop is an independent portfolio project and is not an
official AWS product.

## 18. Author

**Caleb Kanu**

MSc Data Science â€” University of South Wales

AWS Certified Solutions Architect â€“ Associate

AWS Certified Cloud Practitioner

GitHub: https://github.com/kanucaleb

This project was developed as a practical cloud engineering and DevOps portfolio project.

## Dependency Security Assessment

The application dependencies were audited using npm audit
during portfolio finalisation in December 2026.

| Assessment | Result |
|---|---|
| Backend vulnerabilities | 0 reported |
| Frontend vulnerabilities before remediation | 80 |
| Frontend vulnerabilities after remediation | 62 |
| Frontend vulnerability reduction | 22.5% |
| Frontend production build | Passed |
| Frontend homepage test | Passed |

Standard dependency remediation was performed without
forcing breaking upgrades.

The remaining frontend findings comprise 4 low,
44 moderate, 13 high and 1 critical vulnerability.

The remaining critical finding involves websocket-driver,
associated with the inherited development-server tooling.

The deployed architecture serves compiled React assets
through Nginx rather than exposing the React development
server.

Residual build-time and dependency security risks remain.
The React development server should not be publicly exposed.

Further dependency modernisation is a future improvement.
CloudShop is a cloud engineering portfolio demonstration
and is not represented as a production-ready commercial system.
