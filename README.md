# AWS CloudFormation Pattern Library

A comprehensive collection of CloudFormation templates and patterns for deploying infrastructure in AWS Landing Zones.

## Overview

This pattern library provides production-ready CloudFormation templates with security best practices, high availability, and cost optimization built in.

## Quick Start

### Prerequisites

- Python 3.9+
- pip
- (Optional) Go 1.16+ for CloudFormation to Terraform conversion

### Installation

```bash
# Install dependencies
pip install -r requirements.txt

# Serve the documentation locally
mkdocs serve
```

Visit http://127.0.0.1:8000 to view the documentation.

### Using Make (Recommended)

```bash
# Show all available commands
make help

# Install dependencies
make install

# Convert CloudFormation to Terraform
make convert

# Build the site
make build

# Serve locally
make serve

# Run full pipeline
make all
```

### Build Static Site

```bash
mkdocs build
```

The static site will be generated in the `site/` directory.

## CloudFormation to Terraform Conversion

This project includes automated conversion from CloudFormation to Terraform using [cf2tf](https://github.com/DontShaveTheYak/cf2tf).

### Convert Templates

```bash
# Using Python script
python3 scripts/convert_cfn_to_tf.py

# Or using Make
make convert
```

### View Both Formats

The documentation displays both CloudFormation and Terraform in tabbed code blocks:

- Click the **CloudFormation** tab to see YAML templates
- Click the **Terraform** tab to see HCL configuration

### CI/CD Integration

Automatic conversion runs in CI/CD pipelines:

- **GitHub Actions**: `.github/workflows/convert-and-build.yml`
- **GitLab CI**: `.gitlab-ci.yml`

Templates are automatically converted on push to main branch.

## Available Patterns

### Compute
- **[EC2 Instance](docs/patterns/ec2-instance.md)** - Single EC2 instance with security best practices
  - IAM instance profile with SSM access
  - Security group with restricted access
  - CloudWatch monitoring
  - Latest Amazon Linux 2 AMI

- **[EC2 Auto Scaling](docs/patterns/ec2-autoscaling.md)** - Auto Scaling Group with CPU-based scaling
  - Launch template configuration
  - CloudWatch alarms for scaling
  - Multi-AZ deployment
  - Automatic instance recovery

- **[EC2 with ALB](docs/patterns/ec2-alb.md)** - Load-balanced application infrastructure
  - Application Load Balancer
  - Target group with health checks
  - Auto Scaling Group
  - Optional HTTPS with ACM

### Storage
- **[S3 Bucket](docs/patterns/s3-bucket.md)** - Secure S3 bucket with lifecycle policies
  - Server-side encryption
  - Versioning enabled
  - Public access blocked
  - Lifecycle transitions to IA and Glacier

- **[EFS File System](docs/patterns/efs.md)** - Shared file storage across multiple AZs
  - Encrypted at rest
  - Multi-AZ mount targets
  - Lifecycle management
  - Configurable performance modes

### Database
- **[RDS MySQL](docs/patterns/rds-instance.md)** - Production-ready RDS instance with Multi-AZ
  - Secrets Manager integration
  - Automated backups
  - Encrypted storage
  - CloudWatch Logs integration

### Networking
- **[VPC with Subnets](docs/patterns/vpc.md)** - Multi-AZ VPC with public and private subnets
  - Public and private subnets
  - NAT Gateways for HA
  - Internet Gateway
  - Route tables configured

## Project Structure

```
.
├── cloudformation/          # CloudFormation templates
│   ├── ec2-instance.yaml
│   ├── ec2-autoscaling.yaml
│   ├── ec2-alb.yaml
│   ├── s3-bucket.yaml
│   ├── efs.yaml
│   ├── rds-instance.yaml
│   └── vpc.yaml
├── docs/                    # MkDocs documentation
│   ├── index.md
│   ├── patterns/           # Pattern documentation
│   └── best-practices.md
├── mkdocs.yml              # MkDocs configuration
└── requirements.txt        # Python dependencies
```

## Features

- **Code Snippets** - CloudFormation templates embedded in documentation using MkDocs snippets
- **Best Practices** - Security, cost optimization, and operational excellence
- **Deployment Examples** - AWS CLI commands for each pattern
- **Architecture Diagrams** - Visual representation of each pattern
- **Cross-References** - Links between related patterns

## Deploying Templates

### Using AWS Console

1. Navigate to CloudFormation in AWS Console
2. Click "Create stack" → "With new resources"
3. Upload the template file from `cloudformation/` directory
4. Fill in the required parameters
5. Review and create

### Using AWS CLI

```bash
aws cloudformation create-stack \
  --stack-name my-stack \
  --template-body file://cloudformation/template-name.yaml \
  --parameters ParameterKey=Key,ParameterValue=Value \
  --capabilities CAPABILITY_IAM
```

## Documentation

The documentation is built with MkDocs and includes:

- Pattern descriptions and use cases
- Architecture diagrams
- Full CloudFormation templates
- Deployment instructions
- Best practices and security guidelines
- Cost optimization tips
- Monitoring and troubleshooting guides

## Contributing

When adding new patterns:

1. Create the CloudFormation template in `cloudformation/`
2. Create documentation in `docs/patterns/`
3. Update `mkdocs.yml` navigation
4. Test the template in a non-production environment
5. Include deployment examples and best practices

## License

This pattern library is provided as-is for use within the organization.

## Support

For questions or issues, contact the Cloud Platform Team.
