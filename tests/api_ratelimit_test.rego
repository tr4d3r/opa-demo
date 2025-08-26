# API Rate Limiting Tests
package api.ratelimit

import rego.v1

# Mock data for testing
mock_rate_limits := {
    "free": {"requests_per_minute": 10},
    "premium": {"requests_per_minute": 100}
}

mock_requests := [
    {"user_id": "user123", "timestamp": 100},
    {"user_id": "user123", "timestamp": 110},
    {"user_id": "user123", "timestamp": 120}
]

# Test: User under rate limit should be allowed
test_under_rate_limit_allowed if {
    allow with input as {
        "user_id": "user123",
        "user_tier": "free",
        "current_time": 150
    } with data.rate_limits as mock_rate_limits
      with data.requests as mock_requests
}

# Test: User over rate limit should be denied
test_over_rate_limit_denied if {
    # Create more requests than the limit
    many_requests := [{"user_id": "user123", "timestamp": t} | t := numbers.range(140, 151)[_]]
    
    not allow with input as {
        "user_id": "user123",
        "user_tier": "free",
        "current_time": 150
    } with data.rate_limits as mock_rate_limits
      with data.requests as many_requests
}

# Test: Remaining requests calculation
test_remaining_requests if {
    result := remaining_requests with input as {
        "user_id": "user123",
        "user_tier": "free",
        "current_time": 150
    } with data.rate_limits as mock_rate_limits
      with data.requests as mock_requests
    
    result == 7  # 10 limit - 3 current requests
}

# Test: Violation message generation
test_violation_message if {
    many_requests := [{"user_id": "user123", "timestamp": t} | t := numbers.range(140, 151)[_]]
    
    msg := violation with input as {
        "user_id": "user123",
        "user_tier": "free",
        "current_time": 150
    } with data.rate_limits as mock_rate_limits
      with data.requests as many_requests
    
    contains(msg, "exceeded rate limit")
}
