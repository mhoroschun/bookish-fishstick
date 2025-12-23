# CloudFormation to Terraform Conversion Guide

This guide explains how the automated CloudFormation to Terraform conversion works and how to use it.

## Overview

The project uses [cf2tf](https://github.com/DontShaveTheYak/cf2tf) to automatically convert CloudFormation templates to Terraform. The documentation displays both formats side-by-side in tabbed code blocks.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Conversion Pipeline                      │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  CloudFormation Templates (cloudformation/*.yaml)           │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼ (cf2tf)
┌─────────────────────────────────────────────────────────────┐
│  Terraform Files (terraform/*.tf)                           │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼ (update_docs_with_tabs.py)
┌─────────────────────────────────────────────────────────────┐
│  Documentation with Tabs (docs/patterns/*.md)               │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼ (mkdocs build)
┌─────────────────────────────────────────────────────────────┐
│  Static Site with Tabbed Code Blocks (site/)                │
└─────────────────────────────────────────────────────────────┘
```

## Components

### 1. Conversion Scripts

#### convert_cfn_to_tf.py

Python script that:
- Checks for cf2tf installation
- Installs cf2tf if missing (requires Go)
- Converts all CloudFormation templates
- Creates Terraform files in `terraform/` directory
- Handles conversion failures gracefully

**Usage:**
```bash
python3 scripts/convert_cfn_to_tf.py
```

#### convert-to-terraform.sh

Bash alternative with colored output:
```bash
./scripts/convert-to-terraform.sh
```

### 2. Documentation Update Script

#### update_docs_with_tabs.py

Updates documentation to show both formats:

**Before:**
```markdown
## CloudFormation Template

```yaml
--8<-- "cloudformation/ec2-instance.yaml"
```
```

**After:**
```markdown
## Infrastructure as Code Templates

=== "CloudFormation"
    ```yaml
    --8<-- "cloudformation/ec2-instance.yaml"
    ```

=== "Terraform"
    ```hcl
    --8<-- "terraform/ec2-instance.tf"
    ```
```

### 3. CI/CD Pipelines

#### GitHub Actions

`.github/workflows/convert-and-build.yml`:

```yaml
- Convert CloudFormation to Terraform
- Commit Terraform files
- Build MkDocs site
- Deploy to GitHub Pages
```

**Triggers:**
- Push to main
- Changes to cloudformation/, docs/, or mkdocs.yml
- Manual dispatch

#### GitLab CI

`.gitlab-ci.yml`:

```yaml
stages:
  - convert    # Convert templates
  - build      # Build docs
  - deploy     # Deploy to GitLab Pages
```

## Installation

### Prerequisites

1. **Python 3.9+**
   ```bash
   python3 --version
   ```

2. **Go 1.16+** (for cf2tf)
   ```bash
   # macOS
   brew install go
   
   # Ubuntu/Debian
   sudo apt-get install golang-go
   
   # Verify
   go version
   ```

3. **cf2tf**
   ```bash
   go install github.com/DontShaveTheYak/cf2tf@latest
   export PATH=$PATH:$(go env GOPATH)/bin
   cf2tf --version
   ```

### Quick Setup

```bash
# Clone repository
git clone <repository-url>
cd mkdocs-cfn-docs

# Install Python dependencies
pip install -r requirements.txt

# Install cf2tf (if not already installed)
go install github.com/DontShaveTheYak/cf2tf@latest

# Run conversion
make convert

# Update documentation
make update-docs

# Build site
make build

# Serve locally
make serve
```

## Usage

### Manual Conversion

#### Step 1: Convert Templates

```bash
# Using Make
make convert

# Or directly
python3 scripts/convert_cfn_to_tf.py
```

**Output:**
```
=== CloudFormation to Terraform Converter ===

Found 7 CloudFormation templates

Converting: ec2-instance.yaml -> ec2-instance.tf
  ✓ Converted successfully
Converting: s3-bucket.yaml -> s3-bucket.tf
  ✓ Converted successfully
...

=== Conversion Summary ===
Total templates: 7
Successfully converted: 7
Placeholders created: 0
```

#### Step 2: Update Documentation

```bash
# Using Make
make update-docs

# Or directly
python3 scripts/update_docs_with_tabs.py
```

**Output:**
```
=== Updating Documentation with Tabbed Code Blocks ===

Found 7 pattern files

  ✓ ec2-instance.md updated with tabs
  ✓ s3-bucket.md updated with tabs
...

=== Summary ===
Total files: 7
Updated: 7
```

#### Step 3: Build and Test

```bash
# Build site
make build

# Serve locally
make serve

# Visit http://127.0.0.1:8000
```

### Automated Conversion (CI/CD)

#### GitHub Actions

1. Push changes to CloudFormation templates:
   ```bash
   git add cloudformation/new-pattern.yaml
   git commit -m "Add new pattern"
   git push origin main
   ```

2. GitHub Actions automatically:
   - Converts to Terraform
   - Commits Terraform files
   - Builds documentation
   - Deploys to GitHub Pages

#### GitLab CI

Similar workflow for GitLab:
```bash
git push origin main
```

Pipeline runs automatically.

## Conversion Details

### What Gets Converted

✅ **Successfully Converted:**
- EC2 instances and security groups
- S3 buckets and policies
- RDS instances
- VPCs, subnets, route tables
- IAM roles and policies
- Auto Scaling Groups
- Load Balancers
- EFS file systems

⚠️ **May Need Manual Adjustment:**
- Complex intrinsic functions
- Nested stacks (convert to modules)
- Custom resources
- CloudFormation-specific features

### Conversion Mapping

| CloudFormation | Terraform |
|----------------|-----------|
| `AWS::EC2::Instance` | `aws_instance` |
| `AWS::S3::Bucket` | `aws_s3_bucket` |
| `AWS::RDS::DBInstance` | `aws_db_instance` |
| `AWS::EC2::VPC` | `aws_vpc` |
| `AWS::IAM::Role` | `aws_iam_role` |
| `AWS::AutoScaling::AutoScalingGroup` | `aws_autoscaling_group` |
| `AWS::ElasticLoadBalancingV2::LoadBalancer` | `aws_lb` |

### Parameter Conversion

CloudFormation Parameters → Terraform Variables

**CloudFormation:**
```yaml
Parameters:
  InstanceType:
    Type: String
    Default: t3.micro
```

**Terraform:**
```hcl
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
```

### Output Conversion

CloudFormation Outputs → Terraform Outputs

**CloudFormation:**
```yaml
Outputs:
  InstanceId:
    Value: !Ref EC2Instance
```

**Terraform:**
```hcl
output "instance_id" {
  value = aws_instance.main.id
}
```

## Troubleshooting

### Conversion Fails

**Problem:** cf2tf fails to convert a template

**Solution:**
1. Check CloudFormation template syntax
2. Review cf2tf error messages
3. Manually convert complex sections
4. Use placeholder and complete manually

### Missing Terraform Features

**Problem:** CloudFormation feature not available in Terraform

**Solutions:**
- Use Terraform equivalent (e.g., modules for nested stacks)
- Implement with Terraform resources
- Use null_resource with local-exec for custom logic

### Documentation Not Updating

**Problem:** Tabs not appearing in documentation

**Checklist:**
1. Ensure mkdocs.yml has `pymdownx.tabbed` extension
2. Check documentation format matches expected pattern
3. Verify Terraform files exist
4. Run `make update-docs` again
5. Clear browser cache

### Build Errors

**Problem:** MkDocs build fails

**Solutions:**
```bash
# Check for missing files
ls terraform/*.tf

# Validate mkdocs.yml
mkdocs build --strict

# Check snippet paths
grep -r "8<--" docs/
```

## Best Practices

### 1. Version Control

Commit both CloudFormation and Terraform:
```bash
git add cloudformation/*.yaml terraform/*.tf
git commit -m "Update infrastructure templates"
```

### 2. Review Converted Code

Always review Terraform output:
```bash
# View converted file
cat terraform/ec2-instance.tf

# Validate syntax
cd terraform
terraform init
terraform validate
```

### 3. Test Before Production

```bash
# Test CloudFormation
aws cloudformation validate-template \
  --template-body file://cloudformation/template.yaml

# Test Terraform
cd terraform
terraform init
terraform plan
```

### 4. Keep in Sync

When updating CloudFormation:
1. Edit CloudFormation template
2. Run conversion: `make convert`
3. Review Terraform changes
4. Update docs: `make update-docs`
5. Test both formats

### 5. Document Differences

If manual Terraform changes are needed, document them:

```hcl
# Note: This section manually adjusted from CloudFormation
# CloudFormation uses nested stacks, converted to module
module "networking" {
  source = "./modules/networking"
  ...
}
```

## Advanced Usage

### Custom Conversion

Edit `scripts/convert_cfn_to_tf.py` to customize:

```python
def convert_template(cfn_file, tf_file):
    # Add custom conversion logic
    # Pre-process CloudFormation
    # Post-process Terraform
    pass
```

### Selective Conversion

Convert specific templates:

```bash
cf2tf cloudformation/ec2-instance.yaml \
  -o terraform/ec2-instance.tf
```

### Terraform Modules

Organize converted code into modules:

```
terraform/
├── modules/
│   ├── compute/
│   │   └── main.tf
│   ├── networking/
│   │   └── main.tf
│   └── storage/
│       └── main.tf
└── main.tf
```

## Maintenance

### Regular Updates

```bash
# Update cf2tf
go install github.com/DontShaveTheYak/cf2tf@latest

# Update Python dependencies
pip install -r requirements.txt --upgrade

# Re-convert all templates
make clean
make convert
```

### Adding New Patterns

1. Create CloudFormation template:
   ```bash
   vim cloudformation/new-pattern.yaml
   ```

2. Convert to Terraform:
   ```bash
   make convert
   ```

3. Create documentation:
   ```bash
   vim docs/patterns/new-pattern.md
   ```

4. Update navigation in `mkdocs.yml`

5. Update docs with tabs:
   ```bash
   make update-docs
   ```

6. Build and test:
   ```bash
   make build
   make serve
   ```

## Resources

- **cf2tf**: https://github.com/DontShaveTheYak/cf2tf
- **Terraform AWS Provider**: https://registry.terraform.io/providers/hashicorp/aws
- **CloudFormation Docs**: https://docs.aws.amazon.com/cloudformation/
- **MkDocs Material**: https://squidfunk.github.io/mkdocs-material/

## Support

For issues:
- **cf2tf bugs**: https://github.com/DontShaveTheYak/cf2tf/issues
- **Conversion questions**: Contact Cloud Platform Team
- **Documentation**: Review this guide and scripts/README.md
