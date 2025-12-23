.PHONY: help install convert update-docs build serve clean deploy test

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

install: ## Install Python dependencies
	pip install -r requirements.txt

convert: ## Convert CloudFormation to Terraform
	@echo "Converting CloudFormation templates to Terraform..."
	python3 scripts/convert_cfn_to_tf.py

update-docs: ## Update documentation with tabbed code blocks
	@echo "Updating documentation with tabs..."
	python3 scripts/update_docs_with_tabs.py

build: ## Build MkDocs site
	@echo "Building MkDocs site..."
	mkdocs build --strict

serve: ## Serve MkDocs site locally
	@echo "Starting MkDocs development server..."
	@echo "Visit http://127.0.0.1:8000"
	mkdocs serve

clean: ## Clean generated files
	@echo "Cleaning generated files..."
	rm -rf site/
	rm -rf terraform/*.tf

deploy-gh: ## Deploy to GitHub Pages
	@echo "Deploying to GitHub Pages..."
	mkdocs gh-deploy --force

test: ## Test CloudFormation templates
	@echo "Validating CloudFormation templates..."
	@for file in cloudformation/*.yaml; do \
		echo "Validating $$file..."; \
		aws cloudformation validate-template --template-body file://$$file > /dev/null 2>&1 && \
		echo "  ✓ $$file is valid" || \
		echo "  ✗ $$file has errors"; \
	done

test-terraform: ## Validate Terraform files
	@echo "Validating Terraform files..."
	@cd terraform && \
	for file in *.tf; do \
		echo "Validating $$file..."; \
		terraform validate -no-color > /dev/null 2>&1 && \
		echo "  ✓ $$file is valid" || \
		echo "  ⚠ $$file may need review"; \
	done

format-terraform: ## Format Terraform files
	@echo "Formatting Terraform files..."
	terraform fmt -recursive terraform/

all: convert update-docs build ## Run full pipeline: convert, update docs, and build

pipeline: clean install convert update-docs build ## Full CI/CD pipeline

watch: ## Watch for changes and rebuild
	@echo "Watching for changes..."
	@while true; do \
		inotifywait -r -e modify cloudformation/ docs/ mkdocs.yml 2>/dev/null || \
		fswatch -1 cloudformation/ docs/ mkdocs.yml 2>/dev/null || \
		sleep 2; \
		make build; \
	done

init-terraform: ## Initialize Terraform in terraform directory
	@echo "Initializing Terraform..."
	@cd terraform && terraform init

check: ## Run all checks (validate CloudFormation and Terraform)
	@make test
	@make test-terraform

stats: ## Show project statistics
	@echo "=== Project Statistics ==="
	@echo "CloudFormation templates: $$(ls -1 cloudformation/*.yaml 2>/dev/null | wc -l)"
	@echo "Terraform files: $$(ls -1 terraform/*.tf 2>/dev/null | wc -l)"
	@echo "Documentation pages: $$(find docs -name '*.md' | wc -l)"
	@echo "Total lines (CloudFormation): $$(cat cloudformation/*.yaml 2>/dev/null | wc -l)"
	@echo "Total lines (Terraform): $$(cat terraform/*.tf 2>/dev/null | wc -l)"
	@echo "Total lines (Documentation): $$(cat docs/**/*.md docs/*.md 2>/dev/null | wc -l)"
