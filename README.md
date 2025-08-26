# OPA Demo - Open Policy Agent Examples

A comprehensive demonstration of Open Policy Agent (OPA) with practical policy examples, automated testing, and CI/CD integration for both GitHub Actions and GitLab CI/CD.

## 🎯 Overview

This repository showcases how to implement, test, and deploy OPA policies with real-world examples including:

- **Role-Based Access Control (RBAC)** - User permission management
- **Kubernetes Security** - Pod security policy enforcement  
- **API Rate Limiting** - Request throttling and quota management
- **Data Privacy** - GDPR/CCPA compliance policies

## 🏗️ Repository Structure

```
opa-demo/
├── policies/                 # OPA policy files (.rego)
│   ├── rbac.rego            # Role-based access control
│   ├── kubernetes_security.rego  # K8s security policies
│   ├── api_ratelimit.rego   # API rate limiting
│   └── data_privacy.rego    # Data privacy compliance
├── data/                    # Static data for policies
│   ├── rbac_data.json       # User roles and permissions
│   ├── ratelimit_data.json  # Rate limit configurations
│   └── privacy_data.json    # Privacy policy data
├── tests/                   # Policy unit tests
│   ├── rbac_test.rego
│   ├── kubernetes_security_test.rego
│   └── api_ratelimit_test.rego
├── examples/                # Example input data
│   ├── rbac_input.json
│   ├── k8s_pod_input.json
│   ├── ratelimit_input.json
│   └── privacy_input.json
├── scripts/                 # Utility scripts
│   ├── run_tests.sh         # Comprehensive test runner
│   ├── compliance_check.sh  # Policy compliance validation
│   └── demo.sh              # Interactive policy demo
├── .github/workflows/       # GitHub Actions CI/CD
│   └── opa-ci.yml
├── .gitlab-ci.yml          # GitLab CI/CD configuration
└── Dockerfile              # Container setup
```

## 🚀 Quick Start

### Prerequisites

- [OPA (Open Policy Agent)](https://www.openpolicyagent.org/docs/latest/#running-opa) installed
- Docker (optional, for containerized execution)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/opa-demo.git
   cd opa-demo
   ```

2. **Install OPA:**
   ```bash
   # macOS
   brew install opa
   
   # Linux
   curl -L -o opa https://openpolicyagent.org/downloads/latest/opa_linux_amd64_static
   chmod +x opa
   sudo mv opa /usr/local/bin
   
   # Windows
   # Download from https://github.com/open-policy-agent/opa/releases
   ```

3. **Run the tests:**
   ```bash
   ./scripts/run_tests.sh
   ```

## 📋 Policy Examples

### 1. Role-Based Access Control (RBAC)

**Policy:** `policies/rbac.rego`
**Purpose:** Manage user permissions based on roles

```bash
# Test RBAC policy
opa eval -d policies/rbac.rego -d data/rbac_data.json -i examples/rbac_input.json "data.rbac.allow"
```

**Example Use Cases:**
- User authentication and authorization
- API endpoint protection
- Resource access control

### 2. Kubernetes Security

**Policy:** `policies/kubernetes_security.rego`
**Purpose:** Enforce security best practices for Kubernetes workloads

```bash
# Check pod security violations
opa eval -d policies/kubernetes_security.rego -i examples/k8s_pod_input.json "data.kubernetes.security.violations"
```

**Security Checks:**
- Prevent privileged containers
- Enforce resource limits
- Validate image sources
- Require security contexts
- Block root user containers

### 3. API Rate Limiting

**Policy:** `policies/api_ratelimit.rego`
**Purpose:** Control API request rates based on user tiers

```bash
# Check rate limit compliance
opa eval -d policies/api_ratelimit.rego -d data/ratelimit_data.json -i examples/ratelimit_input.json "data.api.ratelimit.allow"
```

**Features:**
- Tiered rate limiting (free, premium, enterprise)
- Time-window based throttling
- Remaining quota calculation

### 4. Data Privacy

**Policy:** `policies/data_privacy.rego`
**Purpose:** Ensure GDPR/CCPA compliance

```bash
# Check privacy compliance
opa eval -d policies/data_privacy.rego -d data/privacy_data.json -i examples/privacy_input.json "data.data.privacy.allow"
```

**Compliance Features:**
- PII detection and consent validation
- Data retention policy enforcement
- Geographic restriction compliance
- Data subject rights (erasure, portability)

## 🧪 Testing

### Run All Tests
```bash
./scripts/run_tests.sh
```

### Run Specific Tests
```bash
# Unit tests only
opa test policies/ tests/ -v

# Syntax validation
opa fmt --list policies/

# Individual policy test
opa eval -d policies/rbac.rego -d data/rbac_data.json -i examples/rbac_input.json "data.rbac.allow"
```

### Compliance Check
```bash
./scripts/compliance_check.sh
```

## 🎬 Interactive Demo

Run the interactive demo to see all policies in action:

```bash
./scripts/demo.sh
```

This script demonstrates:
- Policy evaluation with different inputs
- Violation detection and reporting
- Permission calculations
- Compliance checking

## 🐳 Docker Usage

### Build and Run
```bash
# Build Docker image
docker build -t opa-demo .

# Run tests in container
docker run --rm opa-demo

# Interactive container
docker run -it --rm opa-demo sh
```

### Docker Compose (Optional)
```yaml
version: '3.8'
services:
  opa-demo:
    build: .
    command: opa test /policies /tests -v
    volumes:
      - ./policies:/policies
      - ./tests:/tests
      - ./data:/data
```

## 🔄 CI/CD Integration

### GitHub Actions

The repository includes a comprehensive GitHub Actions workflow (`.github/workflows/opa-ci.yml`) that:

- **Validates** policy syntax and formatting
- **Runs** comprehensive test suites
- **Performs** security scans
- **Builds** and tests Docker images
- **Generates** policy documentation

**Triggers:**
- Push to `main` or `develop` branches
- Pull requests to `main`

### GitLab CI/CD

The GitLab CI configuration (`.gitlab-ci.yml`) provides:

- **Multi-stage** pipeline (validate → test → security → build)
- **Parallel** job execution for faster builds
- **Artifact** collection for test results
- **Docker** image building and registry push
- **Manual** deployment gates

**Pipeline Stages:**
1. `validate` - Policy syntax and formatting
2. `test` - Unit tests and policy evaluation  
3. `security` - Security scanning and compliance
4. `build` - Docker image creation and testing

## 🛠️ Development

### Adding New Policies

1. **Create** the policy file in `policies/`
2. **Add** corresponding test file in `tests/`
3. **Include** example input in `examples/`
4. **Update** data files if needed
5. **Run** tests to validate

### Policy Development Best Practices

- **Use** descriptive package names
- **Include** violation messages for debugging
- **Provide** default deny/allow behavior
- **Add** comprehensive test coverage
- **Document** policy purpose and usage
- **Follow** Rego style guidelines

### Testing Guidelines

- **Test** both allow and deny scenarios
- **Include** edge cases and boundary conditions
- **Use** meaningful test names
- **Validate** violation messages
- **Test** with various input combinations

## 🔧 Configuration

### Environment Variables

- `OPA_VERSION` - OPA version for CI/CD (default: latest)
- `CI_REGISTRY_IMAGE` - Docker registry image name (GitLab)

### Customization

- **Modify** data files in `data/` to match your environment
- **Adjust** rate limits, retention periods, and other policy parameters
- **Add** organization-specific policies and rules
- **Configure** CI/CD variables for your registry and deployment targets

## 📚 Resources

- [OPA Documentation](https://www.openpolicyagent.org/docs/)
- [Rego Language Reference](https://www.openpolicyagent.org/docs/latest/policy-language/)
- [OPA Testing](https://www.openpolicyagent.org/docs/latest/policy-testing/)
- [Kubernetes Admission Controllers](https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/)

## 🤝 Contributing

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/amazing-policy`)
3. **Add** your policy with tests and examples
4. **Run** the test suite (`./scripts/run_tests.sh`)
5. **Commit** your changes (`git commit -m 'Add amazing policy'`)
6. **Push** to the branch (`git push origin feature/amazing-policy`)
7. **Open** a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

- **Issues:** [GitHub Issues](https://github.com/your-username/opa-demo/issues)
- **Discussions:** [GitHub Discussions](https://github.com/your-username/opa-demo/discussions)
- **Documentation:** [Wiki](https://github.com/your-username/opa-demo/wiki)

---

**Happy Policy Authoring!** 🎉
