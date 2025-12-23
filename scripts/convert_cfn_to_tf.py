#!/usr/bin/env python3
"""
Convert CloudFormation templates to Terraform using cf2tf
This script can be run in CI/CD pipelines
"""

import os
import sys
import subprocess
import json
from pathlib import Path

def check_cf2tf_installed():
    """Check if cf2tf is installed"""
    try:
        result = subprocess.run(['cf2tf', '--version'], 
                              capture_output=True, 
                              text=True, 
                              timeout=5)
        return result.returncode == 0
    except (subprocess.TimeoutExpired, FileNotFoundError):
        return False

def install_cf2tf():
    """Install cf2tf using go install"""
    print("Installing cf2tf...")
    try:
        subprocess.run(['go', 'install', 
                       'github.com/DontShaveTheYak/cf2tf@latest'],
                      check=True)
        print("✓ cf2tf installed successfully")
        return True
    except subprocess.CalledProcessError:
        print("✗ Failed to install cf2tf")
        return False
    except FileNotFoundError:
        print("✗ Go is not installed. Please install Go first.")
        return False

def convert_template(cfn_file, tf_file):
    """Convert a single CloudFormation template to Terraform"""
    try:
        # Run cf2tf conversion
        result = subprocess.run(['cf2tf', str(cfn_file), '-o', str(tf_file)],
                              capture_output=True,
                              text=True,
                              timeout=30)
        
        if result.returncode == 0:
            return True, "Success"
        else:
            return False, result.stderr or "Conversion failed"
    except subprocess.TimeoutExpired:
        return False, "Conversion timed out"
    except Exception as e:
        return False, str(e)

def create_placeholder_tf(tf_file, cfn_file):
    """Create a placeholder Terraform file when conversion fails"""
    content = f"""# Terraform configuration converted from CloudFormation
# Source: {cfn_file.name}
# Note: Automated conversion failed. Manual conversion required.

terraform {{
  required_version = ">= 1.0"
  required_providers {{
    aws = {{
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }}
  }}
}}

# TODO: Complete the conversion from CloudFormation
# Original template: {cfn_file}
# Please refer to the CloudFormation template and convert manually.
"""
    tf_file.write_text(content)

def format_terraform(tf_file):
    """Format Terraform file using terraform fmt"""
    try:
        subprocess.run(['terraform', 'fmt', str(tf_file)],
                      capture_output=True,
                      timeout=10)
    except:
        pass  # Ignore formatting errors

def main():
    """Main conversion process"""
    print("=== CloudFormation to Terraform Converter ===\n")
    
    # Check if cf2tf is installed
    if not check_cf2tf_installed():
        print("cf2tf not found. Attempting to install...")
        if not install_cf2tf():
            print("\nError: Could not install cf2tf")
            print("Please install manually:")
            print("  go install github.com/DontShaveTheYak/cf2tf@latest")
            sys.exit(1)
    
    # Create terraform directory
    terraform_dir = Path('terraform')
    terraform_dir.mkdir(exist_ok=True)
    
    # Find all CloudFormation templates
    cfn_dir = Path('cloudformation')
    if not cfn_dir.exists():
        print(f"Error: {cfn_dir} directory not found")
        sys.exit(1)
    
    cfn_files = list(cfn_dir.glob('*.yaml')) + list(cfn_dir.glob('*.yml'))
    
    if not cfn_files:
        print(f"No CloudFormation templates found in {cfn_dir}")
        sys.exit(1)
    
    print(f"Found {len(cfn_files)} CloudFormation templates\n")
    
    # Convert each template
    results = []
    for cfn_file in cfn_files:
        tf_file = terraform_dir / f"{cfn_file.stem}.tf"
        
        print(f"Converting: {cfn_file.name} -> {tf_file.name}")
        
        success, message = convert_template(cfn_file, tf_file)
        
        if success:
            print(f"  ✓ Converted successfully")
            format_terraform(tf_file)
            results.append((cfn_file.name, 'success'))
        else:
            print(f"  ⚠ Conversion failed: {message}")
            print(f"  Creating placeholder file...")
            create_placeholder_tf(tf_file, cfn_file)
            results.append((cfn_file.name, 'placeholder'))
    
    # Print summary
    print("\n=== Conversion Summary ===")
    successful = sum(1 for _, status in results if status == 'success')
    placeholders = sum(1 for _, status in results if status == 'placeholder')
    
    print(f"Total templates: {len(results)}")
    print(f"Successfully converted: {successful}")
    print(f"Placeholders created: {placeholders}")
    
    if placeholders > 0:
        print("\n⚠ Some templates require manual conversion:")
        for name, status in results:
            if status == 'placeholder':
                print(f"  - {name}")
    
    print(f"\nTerraform files created in: terraform/")
    print("\nNext steps:")
    print("  1. Review terraform/*.tf files")
    print("  2. Run: cd terraform && terraform init")
    print("  3. Run: terraform validate")
    
    return 0 if placeholders == 0 else 1

if __name__ == '__main__':
    sys.exit(main())
