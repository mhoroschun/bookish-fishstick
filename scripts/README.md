# Conversion Scripts

This directory contains scripts to automatically convert CloudFormation templates to Terraform and update documentation.

## Scripts Overview

### 1. convert_cfn_to_tf.py

Python script to convert CloudFormation templates to Terraform using cf2tf.

**Usage:**
```bash
python3 scripts/convert_cfn_to_tf.py
```

**Features:**
- Automatically installs cf2tf if not present (requires Go)
- Converts all CloudFormation templates in `cloudformation/` directory
- Creates Terraform files in `terraform/` directory
- Creates placeholders for failed conversions
- Formats Terraform files if terraform CLI is available

**Requirements:**
- Python 3.6+
- Go 1.16+ (for cf2tf installation)

### 2. convert-to-terraform.sh

Bash script alternative for CloudFormation to Terraform conversion.

**Usage:**
```bash
./scripts/convert-to-terraform.sh
```

**Features:**
- Checks for cf2tf and Go installation
- Converts all CloudFormation templates
- Provides colored output for better readability
- Creates terraform directory automatically

**Requirements:**
- Bash
- Go 1.16+

### 3. update_docs_with_tabs.py

Python script to update documentation files with tabbed code blocks showing both CloudFormation and Terraform.

**Usage:**
```bash
python3 scripts/update_docs_with_tabs.py
```

**Features:**
- Automatically updates all pattern documentation files
- Converts single CloudFormation code blocks to tabbed format
- Preserves existing content
- Idempotent (safe to run multiple times)

**Before:**
```markdown
## CloudFormation Template

```yaml title="cloudformation/ec2-instance.yaml"
--8<-- "cloudformation/ec2-instance.yaml"
```
```

**After:**
```markdown
## Infrastructure as Code Templates

=== "CloudFormation"

    ```yaml title="cloudformation/ec2-instance.yaml"
    --8<-- "cloudformation/ec2-instance.yaml"
    ```

=== "Terraform"

    ```hcl title="terraform/ec2-instance.tf"
    --8<-- "terraform/ec2-instance.tf"
    ```
```

## CI/CD Integration

### GitHub Actions

The `.github/workflows/convert-and-build.yml` workflow automatically:

1. Converts CloudFormation to Terraform on push
2. Commits Terraform files back to repository
3. Builds MkDocs site
4. Deploys to GitHub Pages

**Trigger:**
- Push to main branch
- Changes to `cloudformation/`, `docs/`, or `mkdocs.yml`
- Manual workflow dispatch

### GitLab CI

The `.gitlab-ci.yml` pipeline includes:

1. **convert_to_terraform** stage - Converts templates
2. **build_docs** stage - Builds MkDocs site
3. **pages** stage - Deploys to GitLab Pages

**Trigger:**
- Push to main branch
- Changes to `cloudformation/` or `scripts/`

## Installation

### Install cf2tf

**Using Go:**
```bash
go install github.com/DontShaveTheYak/cf2tf@latest
```

**Add to PATH:**
```bash
export PATH=$PATH:$(go env GOPATH)/bin
```

### Install Go (if needed)

**macOS:**
```bash
brew install go
```

**Ubuntu/Debian:**
```bash
sudo apt-get update
sudo apt-get install golang-go
```

**Or download from:** https://golang.org/doc/install

## Manual Conversion Workflow

1. **Add/Update CloudFormation template:**
   ```bash
   # Edit or create template
   vim cloudformation/new-pattern.yaml
   ```

2. **Convert to Terraform:**
   ```bash
   python3 scripts/convert_cfn_to_tf.py
   ```

3. **Review Terraform output:**
   ```bash
   cat terraform/new-pattern.tf
   ```

4. **Update documentation:**
   ```bash
   python3 scripts/update_docs_with_tabs.py
   ```

5. **Build and test:**
   ```bash
   mkdocs build
   mkdocs serve
   ```

## Troubleshooting

### cf2tf not found

**Error:** `cf2tf: command not found`

**Solution:**
```bash
# Install cf2tf
go install github.com/DontShaveTheYak/cf2tf@latest

# Add to PATH
export PATH=$PATH:$(go env GOPATH)/bin

# Verify installation
cf2tf --version
```

### Go not installed

**Error:** `go: command not found`

**Solution:**
- macOS: `brew install go`
- Linux: `sudo apt-get install golang-go`
- Windows: Download from https://golang.org/doc/install

### Conversion fails

Some CloudFormation features may not convert automatically:

- **Intrinsic functions** - May need manual adjustment
- **Custom resources** - Not supported in Terraform
- **Nested stacks** - Convert to Terraform modules
- **CloudFormation-specific features** - Require Terraform equivalents

**Solution:** Review the generated Terraform file and make manual adjustments.

### Documentation not updating

**Error:** Pattern section not found

**Solution:**
Ensure your documentation follows this format:
```markdown
## CloudFormation Template

```yaml title="cloudformation/pattern-name.yaml"
--8<-- "cloudformation/pattern-name.yaml"
```
```

## Best Practices

1. **Review converted Terraform** - Always review and test converted templates
2. **Run terraform validate** - Validate Terraform syntax
3. **Test in non-production** - Test deployments before production use
4. **Version control** - Commit both CloudFormation and Terraform files
5. **Keep in sync** - Update both formats when making changes

## Advanced Usage

### Convert single template

```bash
cf2tf cloudformation/ec2-instance.yaml -o terraform/ec2-instance.tf
```

### Format Terraform files

```bash
terraform fmt terraform/
```

### Validate Terraform

```bash
cd terraform
terraform init
terraform validate
```

### Custom conversion options

Edit `scripts/convert_cfn_to_tf.py` to customize:
- Timeout values
- Error handling
- Output formatting
- Placeholder content

## Contributing

When adding new conversion features:

1. Test with all existing templates
2. Update this README
3. Add error handling
4. Update CI/CD workflows if needed

## Support

For issues with:
- **cf2tf** - https://github.com/DontShaveTheYak/cf2tf/issues
- **Scripts** - Contact Cloud Platform Team
- **Terraform conversion** - Review Terraform documentation
