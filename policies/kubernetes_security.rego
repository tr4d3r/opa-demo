# Kubernetes Security Policy
package kubernetes.security

import rego.v1

# Default violations
violations := []

# Deny privileged containers
violations contains msg if {
    input.kind == "Pod"
    input.spec.containers[_].securityContext.privileged == true
    msg := "Privileged containers are not allowed"
}

# Deny containers running as root
violations contains msg if {
    input.kind == "Pod"
    container := input.spec.containers[_]
    container.securityContext.runAsUser == 0
    msg := sprintf("Container '%s' is running as root user", [container.name])
}

# Require resource limits
violations contains msg if {
    input.kind == "Pod"
    container := input.spec.containers[_]
    not container.resources.limits.memory
    msg := sprintf("Container '%s' must specify memory limits", [container.name])
}

violations contains msg if {
    input.kind == "Pod"
    container := input.spec.containers[_]
    not container.resources.limits.cpu
    msg := sprintf("Container '%s' must specify CPU limits", [container.name])
}

# Deny containers with latest tag
violations contains msg if {
    input.kind == "Pod"
    container := input.spec.containers[_]
    endswith(container.image, ":latest")
    msg := sprintf("Container '%s' uses 'latest' tag which is not allowed", [container.name])
}

# Require security context
violations contains msg if {
    input.kind == "Pod"
    container := input.spec.containers[_]
    not container.securityContext
    msg := sprintf("Container '%s' must define securityContext", [container.name])
}

# Allow only approved registries
approved_registries := [
    "gcr.io",
    "registry.k8s.io",
    "docker.io/library",
    "quay.io"
]

violations contains msg if {
    input.kind == "Pod"
    container := input.spec.containers[_]
    not image_from_approved_registry(container.image)
    msg := sprintf("Container '%s' uses image from unapproved registry", [container.name])
}

image_from_approved_registry(image) if {
    startswith(image, approved_registries[_])
}

# Check if the resource is compliant
compliant if {
    count(violations) == 0
}
