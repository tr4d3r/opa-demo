# Use the official OPA image as base
FROM openpolicyagent/opa:latest-static

# Set working directory
WORKDIR /app

# Copy policies and data
COPY policies/ /policies/
COPY data/ /data/
COPY tests/ /tests/
COPY examples/ /examples/

# Copy scripts
COPY scripts/ /scripts/

# Make scripts executable
RUN chmod +x /scripts/*.sh

# Set default command to run tests
CMD ["opa", "test", "/policies", "/tests", "-v"]

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD opa version || exit 1

# Labels for metadata
LABEL maintainer="your-email@example.com"
LABEL description="OPA Demo with policy examples and CI/CD integration"
LABEL version="1.0"
