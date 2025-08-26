# Role-Based Access Control (RBAC) Policy
package rbac

import rego.v1

# Default deny
default allow := false

# Allow if user has required role
allow if {
    user_has_role(input.user, input.required_role)
}

# Allow if user is admin (admins can do everything)
allow if {
    user_has_role(input.user, "admin")
}

# Check if user has a specific role
user_has_role(user, role) if {
    role in data.users[user].roles
}

# Get user permissions
user_permissions contains permission if {
    user_has_role(input.user, role)
    permission in data.roles[role].permissions
}

# Violation messages for better debugging
violations contains msg if {
    not allow
    msg := sprintf("User '%s' does not have required role '%s' or admin role", [input.user, input.required_role])
}
