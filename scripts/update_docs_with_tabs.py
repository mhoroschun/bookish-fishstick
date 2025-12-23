#!/usr/bin/env python3
"""
Update documentation files to include tabbed code blocks for CloudFormation and Terraform
"""

import re
from pathlib import Path

def update_pattern_doc(doc_file):
    """Update a pattern documentation file to include tabs"""
    
    content = doc_file.read_text()
    
    # Pattern to match the CloudFormation template section
    pattern = r'## CloudFormation Template\n\n```yaml title="(cloudformation/[^"]+)"\n--8<-- "\1"\n```'
    
    # Check if already using tabs
    if '=== "CloudFormation"' in content:
        print(f"  ⊙ {doc_file.name} already has tabs")
        return False
    
    # Find the CloudFormation section
    match = re.search(pattern, content)
    
    if not match:
        print(f"  ⚠ {doc_file.name} - CloudFormation section not found")
        return False
    
    cfn_path = match.group(1)
    tf_path = cfn_path.replace('cloudformation/', 'terraform/').replace('.yaml', '.tf')
    
    # Create the tabbed replacement
    replacement = f'''## Infrastructure as Code Templates

=== "CloudFormation"

    ```yaml title="{cfn_path}"
    --8<-- "{cfn_path}"
    ```

=== "Terraform"

    ```hcl title="{tf_path}"
    --8<-- "{tf_path}"
    ```'''
    
    # Replace the section
    new_content = re.sub(pattern, replacement, content)
    
    # Write back
    doc_file.write_text(new_content)
    
    print(f"  ✓ {doc_file.name} updated with tabs")
    return True

def main():
    """Update all pattern documentation files"""
    print("=== Updating Documentation with Tabbed Code Blocks ===\n")
    
    patterns_dir = Path('docs/patterns')
    
    if not patterns_dir.exists():
        print(f"Error: {patterns_dir} not found")
        return 1
    
    pattern_files = list(patterns_dir.glob('*.md'))
    
    if not pattern_files:
        print(f"No pattern files found in {patterns_dir}")
        return 1
    
    print(f"Found {len(pattern_files)} pattern files\n")
    
    updated = 0
    for doc_file in pattern_files:
        if update_pattern_doc(doc_file):
            updated += 1
    
    print(f"\n=== Summary ===")
    print(f"Total files: {len(pattern_files)}")
    print(f"Updated: {updated}")
    print(f"Already had tabs: {len(pattern_files) - updated}")
    
    return 0

if __name__ == '__main__':
    import sys
    sys.exit(main())
