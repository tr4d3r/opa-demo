#!/bin/bash

# OPA Demo Test Runner
# This script runs comprehensive tests for all OPA policies

set -e

echo "🚀 OPA Demo Test Runner"
echo "======================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if OPA is installed
if ! command -v opa &> /dev/null; then
    echo -e "${RED}❌ OPA is not installed. Please install OPA first.${NC}"
    echo "Visit: https://www.openpolicyagent.org/docs/latest/#running-opa"
    exit 1
fi

echo -e "${GREEN}✅ OPA found: $(opa version)${NC}"

# Function to run a test and capture result
run_test() {
    local test_name="$1"
    local command="$2"
    
    echo -e "\n${YELLOW}🧪 Running: $test_name${NC}"
    if eval "$command"; then
        echo -e "${GREEN}✅ $test_name passed${NC}"
        return 0
    else
        echo -e "${RED}❌ $test_name failed${NC}"
        return 1
    fi
}

# Track test results
passed_tests=0
failed_tests=0

# Test 1: Policy Syntax Validation
if run_test "Policy Syntax Validation" "opa fmt --list policies/"; then
    ((passed_tests++))
else
    ((failed_tests++))
fi

# Test 2: Run Unit Tests
if run_test "Unit Tests" "opa test policies/ tests/ -v"; then
    ((passed_tests++))
else
    ((failed_tests++))
fi

# Test 3: RBAC Policy Evaluation
if run_test "RBAC Policy Evaluation" "opa eval -d policies/rbac.rego -d data/rbac_data.json -i examples/rbac_input.json \"data.rbac.allow\""; then
    ((passed_tests++))
else
    ((failed_tests++))
fi

# Test 4: Kubernetes Security Policy
if run_test "Kubernetes Security Policy" "opa eval -d policies/kubernetes_security.rego -i examples/k8s_pod_input.json \"data.kubernetes.security.violations\""; then
    ((passed_tests++))
else
    ((failed_tests++))
fi

# Test 5: API Rate Limiting Policy
if run_test "API Rate Limiting Policy" "opa eval -d policies/api_ratelimit.rego -d data/ratelimit_data.json -i examples/ratelimit_input.json \"data.api.ratelimit.allow\""; then
    ((passed_tests++))
else
    ((failed_tests++))
fi

# Test 6: Data Privacy Policy
if run_test "Data Privacy Policy" "opa eval -d policies/data_privacy.rego -d data/privacy_data.json -i examples/privacy_input.json \"data.data.privacy.allow\""; then
    ((passed_tests++))
else
    ((failed_tests++))
fi

# Summary
echo -e "\n${YELLOW}📊 Test Summary${NC}"
echo "==============="
echo -e "${GREEN}✅ Passed: $passed_tests${NC}"
echo -e "${RED}❌ Failed: $failed_tests${NC}"

if [ $failed_tests -eq 0 ]; then
    echo -e "\n${GREEN}🎉 All tests passed successfully!${NC}"
    exit 0
else
    echo -e "\n${RED}💥 Some tests failed. Please check the output above.${NC}"
    exit 1
fi
