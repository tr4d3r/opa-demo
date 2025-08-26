# Kubernetes Security Policy Tests
package kubernetes.security

import rego.v1

# Test: Privileged container should be denied
test_privileged_container_denied if {
    input := {
        "kind": "Pod",
        "spec": {
            "containers": [{
                "name": "test-container",
                "securityContext": {"privileged": true}
            }]
        }
    }
    count(violations) > 0 with input as input
}

# Test: Container running as root should be denied
test_root_user_denied if {
    input := {
        "kind": "Pod",
        "spec": {
            "containers": [{
                "name": "test-container",
                "securityContext": {"runAsUser": 0}
            }]
        }
    }
    count(violations) > 0 with input as input
}

# Test: Missing resource limits should generate violations
test_missing_resource_limits if {
    input := {
        "kind": "Pod",
        "spec": {
            "containers": [{
                "name": "test-container",
                "resources": {}
            }]
        }
    }
    count(violations) >= 2 with input as input  # Both CPU and memory limits missing
}

# Test: Latest tag should be denied
test_latest_tag_denied if {
    input := {
        "kind": "Pod",
        "spec": {
            "containers": [{
                "name": "test-container",
                "image": "nginx:latest"
            }]
        }
    }
    count(violations) > 0 with input as input
}

# Test: Unapproved registry should be denied
test_unapproved_registry_denied if {
    input := {
        "kind": "Pod",
        "spec": {
            "containers": [{
                "name": "test-container",
                "image": "malicious-registry.com/bad-image:v1.0"
            }]
        }
    }
    count(violations) > 0 with input as input
}

# Test: Compliant pod should pass
test_compliant_pod if {
    input := {
        "kind": "Pod",
        "spec": {
            "containers": [{
                "name": "test-container",
                "image": "gcr.io/my-project/my-app:v1.0",
                "securityContext": {
                    "runAsUser": 1000,
                    "privileged": false
                },
                "resources": {
                    "limits": {
                        "memory": "256Mi",
                        "cpu": "100m"
                    }
                }
            }]
        }
    }
    compliant with input as input
}
