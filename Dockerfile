# Multi-stage build for Lambda deployment package
FROM golang:1.25-alpine AS builder

# Install build dependencies
RUN apk add --no-cache git zip

# Set working directory
WORKDIR /app

# Copy go mod files first (better layer caching)
COPY go.mod go.sum ./
RUN go mod download

# Copy source code
COPY . .

# Build the Lambda binary
RUN cd cmd/lambda && \
  CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build \
  -tags lambda.norpc \
  -ldflags="-s -w" \
  -o bootstrap main.go

# Create deployment package
RUN mkdir -p /app/build && \
  cd cmd/lambda && \
  zip /app/build/lambda.zip bootstrap

# Final stage - minimal image with just the zip file
FROM scratch AS export
COPY --from=builder /app/build/lambda.zip /lambda.zip