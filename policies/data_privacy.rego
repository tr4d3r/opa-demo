# Data Privacy Policy (GDPR/CCPA Compliance)
package data.privacy

import rego.v1

# Default deny
default allow := false

# Allow if request complies with privacy rules
allow if {
    not contains_pii_without_consent
    not violates_retention_policy
    not violates_geographic_restrictions
}

# Check if request contains PII without proper consent
contains_pii_without_consent if {
    contains_pii
    not has_valid_consent
}

# Detect PII in the request
contains_pii if {
    pii_fields := ["email", "phone", "ssn", "address", "credit_card"]
    field := pii_fields[_]
    input.data[field]
}

# Check if user has given valid consent
has_valid_consent if {
    input.consent.given == true
    input.consent.timestamp > input.current_time - (365 * 24 * 60 * 60)  # 1 year
    "data_processing" in input.consent.purposes
}

# Check retention policy violations
violates_retention_policy if {
    data_age := input.current_time - input.data.created_timestamp
    max_retention := data.retention_policies[input.data.type].max_days * 24 * 60 * 60
    data_age > max_retention
}

# Check geographic restrictions
violates_geographic_restrictions if {
    input.data.type in data.restricted_data_types
    not input.user_location in data.allowed_regions[input.data.type]
}

# Generate violation details
violations contains msg if {
    contains_pii_without_consent
    msg := "Request contains PII without valid user consent"
}

violations contains msg if {
    violates_retention_policy
    msg := sprintf("Data of type '%s' has exceeded retention period", [input.data.type])
}

violations contains msg if {
    violates_geographic_restrictions
    msg := sprintf("Data type '%s' cannot be accessed from region '%s'", [input.data.type, input.user_location])
}

# Data subject rights enforcement
can_delete if {
    input.request_type == "delete"
    input.user_id == input.data.subject_id
    "erasure" in data.subject_rights[input.user_location]
}

can_export if {
    input.request_type == "export"
    input.user_id == input.data.subject_id
    "portability" in data.subject_rights[input.user_location]
}
