# CloudShop — Deployment Evidence

The following screenshots were captured during active AWS
deployment testing on 15 December 2026.

Personal information and selected infrastructure identifiers
have been redacted for public distribution.

## 1. Amazon Cognito Authentication

![Cognito login](screenshots/01-cognito-login.png)

Hosted authentication interface used to authenticate users
before granting access to the application.

## 2. Application Homepage

![Application homepage](screenshots/02-application-homepage.png)

Successfully deployed React frontend accessed through
the HTTPS application domain.

The homepage contains the original demonstration architecture
graphic, which differs from the final CloudShop implementation.

See [the actual architecture](architecture.md).

## 3. Application Load Balancer Target Health

![Healthy targets](screenshots/03-target-health.png)

Both web and application targets reported healthy status.

- Web tier: HTTP port 80.
- Application tier: HTTP port 3000.

## 4. EC2 Auto Scaling

![Auto Scaling Groups](screenshots/04-auto-scaling.png)

Both Terraform-managed Auto Scaling Groups were operating
at their desired capacity with healthy instances.

This screenshot demonstrates baseline instance health,
rather than a scale-out or scale-in event.

## 5. CloudWatch Monitoring

![CloudWatch alarms](screenshots/05-cloudwatch-monitoring.png)

CloudWatch monitoring during active deployment.

The console displayed 23 alarms, including automatically
generated target-tracking alarms.

## 6. AWS WAF

![AWS WAF](screenshots/06-waf-protection.png)

Regional Web ACL configured with five rules and a
capacity utilisation of 1,104 WCUs.

Managed rule groups and rate-based rules were evaluated
in count mode. A custom blocking rule was tested.

## 7. Amazon Cognito User Pool

![Cognito user pool](screenshots/07-cognito-user-pool.png)

Dedicated Cognito user pool provisioned for CloudShop
application authentication.

## 8. Aurora MySQL Serverless v2

![Aurora database](screenshots/08-aurora-database.png)

Successfully deployed Aurora database configuration.

- Available database cluster.
- Single writer instance.
- Serverless capacity.
- Encryption at rest.
- Deletion protection enabled.
- VPC network access.

## 9. Security and Terraform Validation

![Security validation](screenshots/09-security-validation.png)

Observed deployment validation results:

| Validation | Result |
|---|---|
| HTTP-to-HTTPS redirect | HTTP 301 |
| Unauthenticated homepage request | HTTP 302 |
| Unauthenticated API health request | HTTP 302 |
| Unauthenticated transaction API request | HTTP 302 |
| Custom WAF blocking test | HTTP 403 |
| Database encryption | Enabled |
| Database deletion protection | Enabled |
| Terraform validation | Successful |

## Deployment Status

The active application infrastructure was subsequently
shut down to reduce AWS operating costs.

These screenshots represent historical deployment evidence,
not the current live availability of the application.
