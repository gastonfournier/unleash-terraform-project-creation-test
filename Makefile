# Simple Unleash Service Account Setup for Testing
#
# This Makefile creates a service account for Terraform testing
# with preset Docker Unleash configuration.

.PHONY: help setup-service-account update-terraform-provider clean

# Preset values for Docker Unleash (can be overridden by environment variables)
UNLEASH_URL ?= http://localhost:4242
UNLEASH_API_TOKEN ?= *:*.unleash-insecure-admin-api-token
SERVICE_ACCOUNT_NAME ?= terraform-service-account

# Colors for output
GREEN = \033[0;32m
YELLOW = \033[1;33m
BLUE = \033[0;34m
RED = \033[0;31m
NC = \033[0m # No Color

help: ## Show available targets
	@echo "$(BLUE)Unleash Service Account Setup for Terraform$(NC)"
	@echo ""
	@echo "$(YELLOW)Current Configuration:$(NC)"
	@echo "  UNLEASH_URL: $(UNLEASH_URL)"
	@echo "  SERVICE_ACCOUNT_NAME: $(SERVICE_ACCOUNT_NAME)"
	@echo ""
	@echo "$(YELLOW)Targets:$(NC)"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-25s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(YELLOW)Environment Variable Overrides:$(NC)"
	@echo "  $(GREEN)UNLEASH_URL$(NC)              Override Unleash instance URL"
	@echo "  $(GREEN)UNLEASH_API_TOKEN$(NC)        Override API token"
	@echo "  $(GREEN)SERVICE_ACCOUNT_NAME$(NC)     Override service account name"
	@echo ""
	@echo "$(YELLOW)Examples:$(NC)"
	@echo "  make setup-service-account"
	@echo "  UNLEASH_URL=https://my-instance.com make setup-service-account"
	@echo "  UNLEASH_API_TOKEN=my-token SERVICE_ACCOUNT_NAME=my-sa make setup-service-account"

setup-service-account: ## Create service account and update provider.tf
	@echo "$(BLUE)Setting up service account for Terraform...$(NC)"
	@echo "$(YELLOW)Step 1: Creating service account$(NC)"
	@response=$$(curl -s -w "%{http_code}" -o ./generated/service_account.json \
		-X POST "$(UNLEASH_URL)/api/admin/service-account" \
		-H "Authorization: Bearer $(UNLEASH_API_TOKEN)" \
		-H "Content-Type: application/json" \
		-d '{"name": "$(SERVICE_ACCOUNT_NAME)", "username": "terraform", "description": "Service account for Terraform", "rootRole": 1}'); \
	if [ "$$response" = "201" ]; then \
		echo "$(GREEN)✓ Service account created$(NC)"; \
		service_account_id=$$(jq -r '.id' ./generated/service_account.json); \
	elif [ "$$response" = "409" ]; then \
		echo "$(YELLOW)Service account exists, fetching ID...$(NC)"; \
		curl -s "$(UNLEASH_URL)/api/admin/service-account" \
			-H "Authorization: Bearer $(UNLEASH_API_TOKEN)" | \
			jq -r '.serviceAccounts[] | select(.name == "$(SERVICE_ACCOUNT_NAME)") | .id' > ./generated/service_account_id.txt; \
		service_account_id=$$(cat ./generated/service_account_id.txt); \
	else \
		echo "$(RED)Failed to create service account (HTTP $$response)$(NC)"; \
		cat ./generated/service_account.json; exit 1; \
	fi; \
	echo "$(YELLOW)Step 2: Creating token$(NC)"; \
	token_response=$$(curl -s -w "%{http_code}" -o ./generated/token.json \
		-X POST "$(UNLEASH_URL)/api/admin/service-account/$$service_account_id/token" \
		-H "Authorization: Bearer $(UNLEASH_API_TOKEN)" \
		-H "Content-Type: application/json" \
		-d '{"description": "Terraform token", "expiresAt": "2050-12-31T23:59:59Z"}'); \
	if [ "$$token_response" = "201" ]; then \
		echo "$(GREEN)✓ Token created$(NC)"; \
		secret=$$(jq -r '.secret' ./generated/token.json); \
		$(MAKE) update-terraform-provider SECRET=$$secret; \
		echo "$(GREEN)✓ Setup complete! provider.tf updated with new token$(NC)"; \
	else \
		echo "$(RED)Failed to create token (HTTP $$token_response)$(NC)"; \
		cat ./generated/token.json; exit 1; \
	fi

update-terraform-provider: ## Update provider.tf with the service account token
	@if [ -z "$(SECRET)" ]; then \
		echo "$(RED)SECRET variable is required$(NC)"; exit 1; \
	fi
	@echo "$(YELLOW)Updating provider.tf...$(NC)"
	@sed -i 's|base_url      = ".*"|base_url      = "$(UNLEASH_URL)"|' provider.tf
	@sed -i 's|authorization = ".*"|authorization = "$(SECRET)"|' provider.tf
	@echo "$(GREEN)✓ provider.tf updated$(NC)"

clean: ## Clean up temporary files
	@echo "$(BLUE)Cleaning up...$(NC)"
	@rm -f ./generated/service_account.json ./generated/token.json ./generated/service_account_id.txt
	@echo "$(GREEN)✓ Cleanup complete$(NC)"

test-connection: ## Test connection to Unleash
	@echo "$(BLUE)Testing connection to Unleash...$(NC)"
	@if curl -s -f "$(UNLEASH_URL)/health" > /dev/null; then \
		echo "$(GREEN)✓ Unleash is running at $(UNLEASH_URL)$(NC)"; \
	else \
		echo "$(RED)✗ Cannot connect to Unleash at $(UNLEASH_URL)$(NC)"; \
		echo "$(YELLOW)Make sure Docker Unleash is running:$(NC)"; \
		echo "  docker run -p 4242:4242 unleashorg/unleash-server"; \
		exit 1; \
	fi

show-current-token: ## Display current token in provider.tf
	@echo "$(BLUE)Current authorization in provider.tf:$(NC)"
	@grep 'authorization' provider.tf || echo "$(RED)No authorization found in provider.tf$(NC)"
