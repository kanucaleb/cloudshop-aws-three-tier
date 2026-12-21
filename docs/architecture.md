# CloudShop AWS Architecture

## Logical Infrastructure Architecture

```mermaid
flowchart TD

    User["User / Browser"]

    subgraph AWS["AWS London Region - eu-west-2"]

        DNS["Amazon Route 53<br/>Public DNS"]
        WAF["AWS WAF<br/>Web ACL"]
        ACM["AWS Certificate Manager"]
        Cognito["Amazon Cognito<br/>Authentication and MFA"]

        subgraph VPC["CloudShop VPC - 10.20.0.0/16"]

            IGW["Internet Gateway"]

            subgraph Public["Public Subnets - 2 AZs"]
                PublicALB["Public Application Load Balancer<br/>HTTPS 443 / HTTP redirect"]
            end

            subgraph Web["Private Web Subnets - 2 AZs"]
                subgraph WebASG["Web Auto Scaling Group - Min 1 / Max 2"]
                    Web1["EC2 - React / Nginx<br/>AZ 1"]
                    Web2["EC2 - React / Nginx<br/>AZ 2"]
                end
            end

            subgraph App["Private Application Subnets - 2 AZs"]

                InternalALB["Internal Application Load Balancer<br/>HTTP 80"]

                subgraph AppASG["App Auto Scaling Group - Min 1 / Max 2"]
                    App1["EC2 - Node.js / Express<br/>AZ 1"]
                    App2["EC2 - Node.js / Express<br/>AZ 2"]
                end

                Endpoint["Secrets Manager<br/>Interface VPC Endpoints"]

                EICE["EC2 Instance Connect Endpoint"]
            end

            subgraph DB["Private Database Subnets - 2 AZs"]
                Aurora["Aurora MySQL Serverless v2<br/>Single Writer<br/>Encrypted / TLS"]
            end

        end

        PrivateDNS["Route 53 Private Hosted Zone<br/>api.cloudshop.internal"]

        Secrets["AWS Secrets Manager<br/>Restricted Application Credentials"]

        IAM["AWS IAM<br/>EC2 Roles and Policies"]

        CW["Amazon CloudWatch<br/>Metrics and Alarms"]

        SNS["Amazon SNS<br/>Email Notifications"]

    end

    User -. DNS resolution .-> DNS
    DNS -. Alias record .-> PublicALB

    User -->|HTTPS 443| IGW
    IGW --> PublicALB

    WAF -. Traffic inspection .-> PublicALB
    ACM -. TLS certificate .-> PublicALB
    PublicALB <-->|Authentication| Cognito
    User <-->|Hosted sign-in| Cognito

    PublicALB -->|HTTP 80| Web1
    PublicALB -->|HTTP 80| Web2

    Web1 -->|HTTP 80| InternalALB
    Web2 -->|HTTP 80| InternalALB

    PrivateDNS -. Alias record .-> InternalALB

    InternalALB -->|HTTP 3000| App1
    InternalALB -->|HTTP 3000| App2

    App1 -->|MySQL TLS 3306| Aurora
    App2 -->|MySQL TLS 3306| Aurora

    App1 -->|HTTPS 443| Endpoint
    App2 -->|HTTPS 443| Endpoint

    Endpoint -->|PrivateLink| Secrets

    IAM -. Instance permissions .-> AppASG
    IAM -. Instance roles .-> WebASG

    EICE -. Administrative SSH 22 .-> AppASG

    WebASG -. Metrics .-> CW
    AppASG -. Metrics .-> CW
    PublicALB -. Metrics .-> CW
    InternalALB -. Metrics .-> CW
    Aurora -. Metrics .-> CW

    CW --> SNS

    classDef compute fill:#fff1df,stroke:#ed8b00,color:#222
    classDef database fill:#e8f0ff,stroke:#3366cc,color:#222
    classDef networking fill:#f0e8ff,stroke:#805ad5,color:#222
    classDef security fill:#ffe8ed,stroke:#c53060,color:#222
    classDef monitoring fill:#fce7f3,stroke:#be185d,color:#222

    class Web1,Web2,App1,App2 compute
    class Aurora database
    class DNS,PrivateDNS,PublicALB,InternalALB,IGW,Endpoint,EICE networking
    class WAF,ACM,Cognito,Secrets,IAM security
    class CW,SNS monitoring
```

## Architecture Notes

- The VPC contains eight subnets distributed across two Availability Zones.
- Web and application EC2 instances have no public IP addresses.
- Public application access is restricted to an approved IPv4 CIDR.
- The public ALB terminates HTTPS and integrates with Amazon Cognito.
- Nginx proxies API requests through the internal ALB.
- The Secrets Manager interface endpoints reside in the private application subnets.
- Application instances retrieve restricted database credentials at runtime.
- Aurora uses a single writer and does not have a dedicated read replica.
- Both Auto Scaling Groups have a minimum and initial desired capacity of one and a maximum capacity of two.
- The diagram illustrates possible instance placement across both Availability Zones, not continuous two-instance operation.
- No NAT Gateway is deployed.
- CloudWatch and SNS provide monitoring and notifications.
- GitHub Actions validates source code without deploying AWS infrastructure.
- The diagram represents the active deployment architecture before cost-saving shutdown.
