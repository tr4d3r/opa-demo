# RBAC Policy Tests
package rbac

import rego.v1

# Test data
mock_users := {
    "alice": {"roles": ["developer", "user"]},
    "bob": {"roles": ["admin", "user"]},
    "charlie": {"roles": ["user"]}
}

mock_roles := {
    "admin": {"permissions": ["read", "write", "delete", "admin"]},
    "developer": {"permissions": ["read", "write"]},
    "user": {"permissions": ["read"]}
}

# Test: Admin should be allowed access
test_admin_access_allowed if {
    allow with input as {"user": "bob", "required_role": "developer"}
        with data.users as mock_users
        with data.roles as mock_roles
}

# Test: User with required role should be allowed
test_user_with_role_allowed if {
    allow with input as {"user": "alice", "required_role": "developer"}
        with data.users as mock_users
        with data.roles as mock_roles
}

# Test: User without required role should be denied
test_user_without_role_denied if {
    not allow with input as {"user": "charlie", "required_role": "developer"}
        with data.users as mock_users
        with data.roles as mock_roles
}

# Test: User permissions are correctly calculated
test_user_permissions if {
    permissions := user_permissions with input as {"user": "alice"}
        with data.users as mock_users
        with data.roles as mock_roles
    "read" in permissions
    "write" in permissions
    not "delete" in permissions
}

# Test: Violation message is generated for unauthorized access
test_violation_message if {
    result := violations with input as {"user": "charlie", "required_role": "developer"}
        with data.users as mock_users
        with data.roles as mock_roles
    count(result) > 0
}
