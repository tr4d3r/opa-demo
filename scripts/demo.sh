#!/bin/bash

# OPA Policy Evaluation Script
# Demonstrates how to evaluate policies with different inputs

set -e

echo "🎯 OPA Policy Evaluation Demo"
echo "============================="

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if OPA is installed
if ! command -v opa &> /dev/null; then
    echo "❌ OPA is not installed. Please install OPA first."
    exit 1
fi

echo -e "${GREEN}✅ OPA found: $(opa version)${NC}\n"

# Function to run policy evaluation
evaluate_policy() {
    local title="$1"
    local policy="$2"
    local data_file="$3"
    local input_file="$4"
    local query="$5"
    
    echo -e "${YELLOW}🔍 $title${NC}"
    echo "Policy: $policy"
    echo "Data: $data_file"
    echo "Input: $input_file"
    echo "Query: $query"
    echo "Result:"
    
    if [ -n "$data_file" ]; then
        opa eval -d "$policy" -d "$data_file" -i "$input_file" "$query" --format pretty
    else
        opa eval -d "$policy" -i "$input_file" "$query" --format pretty
    fi
    
    echo -e "${BLUE}---${NC}\n"
}

# RBAC Policy Examples
echo -e "${BLUE}🔐 Role-Based Access Control Examples${NC}"
echo "======================================"

# Test 1: User with sufficient privileges
evaluate_policy \
    "User with Developer Role" \
    "policies/rbac.rego" \
    "data/rbac_data.json" \
    "examples/rbac_input.json" \
    "data.rbac.allow"

# Test 2: Get user permissions
evaluate_policy \
    "User Permissions" \
    "policies/rbac.rego" \
    "data/rbac_data.json" \
    "examples/rbac_input.json" \
    "data.rbac.user_permissions"

# Test 3: Check violations
evaluate_policy \
    "Access Violations" \
    "policies/rbac.rego" \
    "data/rbac_data.json" \
    "examples/rbac_input.json" \
    "data.rbac.violations"

# Kubernetes Security Policy Examples
echo -e "${BLUE}🚢 Kubernetes Security Examples${NC}"
echo "==============================="

evaluate_policy \
    "Pod Security Violations" \
    "policies/kubernetes_security.rego" \
    "" \
    "examples/k8s_pod_input.json" \
    "data.kubernetes.security.violations"

evaluate_policy \
    "Pod Compliance Status" \
    "policies/kubernetes_security.rego" \
    "" \
    "examples/k8s_pod_input.json" \
    "data.kubernetes.security.compliant"

# API Rate Limiting Examples
echo -e "${BLUE}⚡ API Rate Limiting Examples${NC}"
echo "============================="

evaluate_policy \
    "Rate Limit Check" \
    "policies/api_ratelimit.rego" \
    "data/ratelimit_data.json" \
    "examples/ratelimit_input.json" \
    "data.api.ratelimit.allow"

evaluate_policy \
    "Remaining Requests" \
    "policies/api_ratelimit.rego" \
    "data/ratelimit_data.json" \
    "examples/ratelimit_input.json" \
    "data.api.ratelimit.remaining_requests"

# Data Privacy Examples
echo -e "${BLUE}🔒 Data Privacy Examples${NC}"
echo "========================"

evaluate_policy \
    "Privacy Compliance Check" \
    "policies/data_privacy.rego" \
    "data/privacy_data.json" \
    "examples/privacy_input.json" \
    "data.data.privacy.allow"

evaluate_policy \
    "Privacy Violations" \
    "policies/data_privacy.rego" \
    "data/privacy_data.json" \
    "examples/privacy_input.json" \
    "data.data.privacy.violations"

echo -e "${GREEN}🎉 Policy evaluation demo completed!${NC}"
