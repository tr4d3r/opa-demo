#!/bin/bash

# Compliance Check Script
# Validates policies against security and compliance standards

set -e

echo "🔒 OPA Policy Compliance Check"
echo "=============================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

compliance_issues=0

echo -e "${YELLOW}📋 Checking compliance requirements...${NC}\n"

# Check 1: Ensure all policies have proper package declarations
echo "1. Checking package declarations..."
for policy in policies/*.rego; do
    if ! grep -q "^package " "$policy"; then
        echo -e "${RED}❌ $policy is missing package declaration${NC}"
        ((compliance_issues++))
    else
        echo -e "${GREEN}✅ $policy has proper package declaration${NC}"
    fi
done

# Check 2: Ensure no hardcoded secrets
echo -e "\n2. Checking for hardcoded secrets..."
secret_patterns=("password" "secret" "token" "api_key" "private_key")
for pattern in "${secret_patterns[@]}"; do
    if grep -ri "$pattern" policies/ data/ examples/; then
        echo -e "${RED}❌ Found potential hardcoded secret: $pattern${NC}"
        ((compliance_issues++))
    fi
done

if [ $compliance_issues -eq 0 ]; then
    echo -e "${GREEN}✅ No hardcoded secrets found${NC}"
fi

# Check 3: Ensure proper error handling
echo -e "\n3. Checking error handling patterns..."
error_patterns=("violations" "errors" "deny" "default")
for policy in policies/*.rego; do
    has_error_handling=false
    for pattern in "${error_patterns[@]}"; do
        if grep -q "$pattern" "$policy"; then
            has_error_handling=true
            break
        fi
    done
    
    if [ "$has_error_handling" = false ]; then
        echo -e "${RED}❌ $policy may lack proper error handling${NC}"
        ((compliance_issues++))
    else
        echo -e "${GREEN}✅ $policy has error handling${NC}"
    fi
done

# Check 4: Ensure policies follow naming conventions
echo -e "\n4. Checking naming conventions..."
for policy in policies/*.rego; do
    filename=$(basename "$policy")
    if [[ ! "$filename" =~ ^[a-z_]+\.rego$ ]]; then
        echo -e "${RED}❌ $policy doesn't follow naming convention (lowercase with underscores)${NC}"
        ((compliance_issues++))
    else
        echo -e "${GREEN}✅ $policy follows naming convention${NC}"
    fi
done

# Check 5: Ensure test coverage
echo -e "\n5. Checking test coverage..."
for policy in policies/*.rego; do
    policy_name=$(basename "$policy" .rego)
    test_file="tests/${policy_name}_test.rego"
    
    if [ ! -f "$test_file" ]; then
        echo -e "${RED}❌ Missing test file for $policy${NC}"
        ((compliance_issues++))
    else
        echo -e "${GREEN}✅ Test file exists for $policy${NC}"
    fi
done

# Check 6: Validate policy syntax
echo -e "\n6. Validating policy syntax..."
if command -v opa &> /dev/null; then
    for policy in policies/*.rego; do
        if opa parse "$policy" > /dev/null 2>&1; then
            echo -e "${GREEN}✅ $policy syntax is valid${NC}"
        else
            echo -e "${RED}❌ $policy has syntax errors${NC}"
            ((compliance_issues++))
        fi
    done
else
    echo -e "${YELLOW}⚠️ OPA not found, skipping syntax validation${NC}"
fi

# Summary
echo -e "\n${YELLOW}📊 Compliance Summary${NC}"
echo "===================="

if [ $compliance_issues -eq 0 ]; then
    echo -e "${GREEN}🎉 All compliance checks passed!${NC}"
    exit 0
else
    echo -e "${RED}💥 Found $compliance_issues compliance issues${NC}"
    echo -e "${YELLOW}Please fix the issues above before proceeding.${NC}"
    exit 1
fi
