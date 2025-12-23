# Quick Start Guide

## View the Documentation

### Option 1: Local Development Server

```bash
# Install dependencies
pip install -r requirements.txt

# Start the server
mkdocs serve

# Visit http://127.0.0.1:8000
```

### Option 2: Build Static Site

```bash
# Build the site
mkdocs build

# Open site/index.html in your browser
open site/index.html
```

## Deploy a CloudFormation Template

### Example: Deploy an EC2 Instance

```bash
aws cloudformation create-stack \
  --stack-name my-ec2-instance \
  --template-body file://cloudformation/ec2-instance.yaml \
  --parameters \
    ParameterKey=KeyName,ParameterValue=my-keypair \
    ParameterKey=VpcId,ParameterValue=vpc-xxxxx \
    ParameterKey=SubnetId,ParameterValue=subnet-xxxxx \
  --capabilities CAPABILITY_IAM
```

### Example: Deploy a VPC

```bash
aws cloudformation create-stack \
  --stack-name my-vpc \
  --template-body file://cloudformation/vpc.yaml
```

### Example: Deploy Auto Scaling Group

```bash
aws cloudformation create-stack \
  --stack-name my-asg \
  --template-body file://cloudformation/ec2-autoscaling.yaml \
  --parameters \
    ParameterKey=VpcId,ParameterValue=vpc-xxxxx \
    ParameterKey=SubnetIds,ParameterValue="subnet-xxxxx,subnet-yyyyy" \
  --capabilities CAPABILITY_IAM
```

## Available Templates

| Template | Description | Use Case |
|----------|-------------|----------|
| `ec2-instance.yaml` | Single EC2 instance | Simple workloads, bastion hosts |
| `ec2-autoscaling.yaml` | Auto Scaling Group | Scalable applications |
| `ec2-alb.yaml` | EC2 with Load Balancer | High-availability web apps |
| `s3-bucket.yaml` | Secure S3 bucket | Object storage |
| `efs.yaml` | EFS file system | Shared file storage |
| `rds-instance.yaml` | RDS MySQL database | Relational database |
| `vpc.yaml` | VPC with subnets | Network foundation |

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
├── docs/                    # Documentation source
│   ├── index.md
│   ├── patterns/           # Pattern documentation
│   └── best-practices.md
├── site/                    # Generated static site
├── mkdocs.yml              # MkDocs configuration
└── requirements.txt        # Python dependencies
```

## Key Features

- **Code Snippets**: CloudFormation templates embedded in docs using `--8<--` syntax
- **Syntax Highlighting**: YAML syntax highlighting with line numbers
- **Copy Button**: One-click copy for code blocks
- **Search**: Full-text search across all documentation
- **Navigation**: Organized by resource type (Compute, Storage, Database, Networking)
- **Best Practices**: Security, cost optimization, and operational guidance

## Customizing Templates

1. Copy a template from `cloudformation/`
2. Modify parameters and resources
3. Test in a non-production environment
4. Deploy using AWS CLI or Console

## Adding New Patterns

1. Create CloudFormation template in `cloudformation/`
2. Create documentation in `docs/patterns/`
3. Update `mkdocs.yml` navigation
4. Rebuild: `mkdocs build`

## Getting Help

- View full documentation: `mkdocs serve`
- Check CloudFormation events for deployment issues
- Review AWS CloudFormation documentation
- Contact Cloud Platform Team

## Common Commands

```bash
# Validate template
aws cloudformation validate-template \
  --template-body file://cloudformation/template.yaml

# Check stack status
aws cloudformation describe-stacks \
  --stack-name my-stack

# Get stack outputs
aws cloudformation describe-stacks \
  --stack-name my-stack \
  --query 'Stacks[0].Outputs'

# Delete stack
aws cloudformation delete-stack \
  --stack-name my-stack

# List all stacks
aws cloudformation list-stacks \
  --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE
```

## Next Steps

1. Browse the documentation at http://127.0.0.1:8000
2. Review the [Best Practices](docs/best-practices.md) guide
3. Choose a pattern that fits your use case
4. Customize parameters for your environment
5. Deploy and test in a non-production environment
6. Roll out to production

## Support

For questions or issues:
- Review the documentation
- Check CloudFormation events and logs
- Contact the Cloud Platform Team
