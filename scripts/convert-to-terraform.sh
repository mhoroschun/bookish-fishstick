#!/bin/bash
# Convert CloudFormation templates to Terraform using cf2tf

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== CloudFormation to Terraform Converter ===${NC}"

# Check if cf2tf is installed
if ! command -v cf2tf &> /dev/null; then
    echo -e "${YELLOW}cf2tf not found. Installing...${NC}"
    
    # Check if Go is installed
    if ! command -v go &> /dev/null; then
        echo -e "${RED}Error: Go is not installed. Please install Go first:${NC}"
        echo "  macOS: brew install go"
        echo "  Linux: sudo apt-get install golang-go"
        echo "  Or visit: https://golang.org/doc/install"
        exit 1
    fi
    
    # Install cf2tf
    echo "Installing cf2tf..."
    go install github.com/DontShaveTheYak/cf2tf@latest
    
    # Add Go bin to PATH if not already there
    export PATH=$PATH:$(go env GOPATH)/bin
    
    if ! command -v cf2tf &> /dev/null; then
        echo -e "${RED}Error: cf2tf installation failed${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}cf2tf installed successfully${NC}"
fi

# Create terraform directory if it doesn't exist
mkdir -p terraform

# Convert each CloudFormation template
echo -e "\n${GREEN}Converting CloudFormation templates to Terraform...${NC}\n"

for cfn_file in cloudformation/*.yaml; do
    if [ -f "$cfn_file" ]; then
        filename=$(basename "$cfn_file" .yaml)
        tf_file="terraform/${filename}.tf"
        
        echo -e "Converting: ${YELLOW}$cfn_file${NC} -> ${GREEN}$tf_file${NC}"
        
        # Convert using cf2tf
        if cf2tf "$cfn_file" -o "$tf_file" 2>/dev/null; then
            echo -e "  ✓ Converted successfully"
        else
            echo -e "  ${RED}✗ Conversion failed, trying alternative method...${NC}"
            
            # Try with different options or create a basic conversion
            # cf2tf sometimes fails on complex templates, so we'll create a placeholder
            cat > "$tf_file" <<EOF
# Terraform configuration converted from CloudFormation
# Source: $cfn_file
# Note: This is a generated file. Manual review and adjustments may be required.

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# TODO: Review and complete the conversion from CloudFormation
# The automated conversion encountered issues with this template.
# Please refer to the CloudFormation template and convert manually.

# Original CloudFormation template: $cfn_file
EOF
            echo -e "  ${YELLOW}⚠ Created placeholder - manual conversion needed${NC}"
        fi
        
        # Format the Terraform file if terraform is installed
        if command -v terraform &> /dev/null; then
            terraform fmt "$tf_file" 2>/dev/null || true
        fi
    fi
done

echo -e "\n${GREEN}=== Conversion Complete ===${NC}"
echo -e "Terraform files created in: ${YELLOW}terraform/${NC}"
echo -e "\n${YELLOW}Important:${NC} Please review the generated Terraform files."
echo "Some CloudFormation features may require manual adjustment."
echo ""
echo "Next steps:"
echo "  1. Review terraform/*.tf files"
echo "  2. Run: terraform init"
echo "  3. Run: terraform validate"
echo "  4. Test in a non-production environment"
