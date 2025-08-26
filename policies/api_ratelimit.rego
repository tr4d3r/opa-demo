# API Rate Limiting Policy
package api.ratelimit

import rego.v1

# Default allow
default allow := false

# Allow if under rate limit
allow if {
    count(user_requests) <= data.rate_limits[input.user_tier].requests_per_minute
}

# Get user requests in the current time window
user_requests contains request if {
    request := data.requests[_]
    request.user_id == input.user_id
    request.timestamp >= input.current_time - 60  # Last 60 seconds
}

# Violation for rate limit exceeded
violation := msg if {
    not allow
    msg := sprintf("User '%s' has exceeded rate limit of %d requests per minute for tier '%s'", 
        [input.user_id, data.rate_limits[input.user_tier].requests_per_minute, input.user_tier])
}

# Get remaining requests
remaining_requests := max_requests - current_requests if {
    max_requests := data.rate_limits[input.user_tier].requests_per_minute
    current_requests := count(user_requests)
}

# Time until rate limit resets
reset_time := earliest_request_time + 60 if {
    earliest_request_time := min([request.timestamp | request := user_requests[_]])
}
