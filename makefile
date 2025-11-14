.PHONY: help build clean test lint docker-build deploy

# Variables
PROJECT_NAME := learn-docker
BUILD_DIR := build
LAMBDA_ZIP := $(BUILD_DIR)/lambda.zip

# Default target
help:
	@echo "Available targets:"
	@echo "  build          - Build Lambda zip using Docker"
	@echo "  clean          - Remove build artifacts"
	@echo "  test           - Run tests"
	@echo "  lint           - Run linters"
	@echo "  deploy         - Build and deploy to AWS"

# Build Lambda zip using Docker
build:
	@echo "🐳 Building Lambda package with Docker..."
	@mkdir -p $(BUILD_DIR)
	@docker build --target builder -t $(PROJECT_NAME)-builder .
	@docker create --name temp-container $(PROJECT_NAME)-builder
	@docker cp temp-container:/app/build/lambda.zip $(BUILD_DIR)/lambda.zip
	@docker rm temp-container
	@echo "✅ Lambda built successfully at $(LAMBDA_ZIP)"

# Clean build artifacts
clean:
	@echo "🧹 Cleaning build artifacts..."
	@rm -rf $(BUILD_DIR)
	@docker rmi $(PROJECT_NAME)-builder 2>/dev/null || true
	@echo "✅ Cleaned"

# Run tests
test:
	@echo "🧪 Running tests..."
	@go test ./tests/... -v -cover

# Run linters
lint:
	@echo "🔍 Running linters..."
	@go vet ./...
	@gofmt -s -l .

# Build and deploy to AWS
deploy: clean build
	@echo "🚀 Deploying to AWS..."
	@cd terraform/envs/dev && terraform apply -auto-approve
	@echo "✅ Deployment complete!"