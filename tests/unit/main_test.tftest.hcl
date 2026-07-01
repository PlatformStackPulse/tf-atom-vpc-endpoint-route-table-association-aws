# Unit Tests — tf-atom-vpc-endpoint-route-table-association-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# All assertions are on plan-KNOWN values (tf-label id, resource count,
# input pass-throughs, and the plan-known `enabled` output). Computed
# attributes like the association `id` are unknown under a mock provider
# and are therefore not asserted on.
#
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose
# Run one:          terraform test -test-directory=tests/unit -run "creates_when_enabled"

mock_provider "aws" {}

variables {
  # tf-label context inputs
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module's own required inputs (valid-looking sample values)
  route_table_id  = "rtb-0123456789abcdef0"
  vpc_endpoint_id = "vpce-0123456789abcdef0"
}

# ---------------------------------------------------------------------------
# When enabled (default), the association resource is planned and the
# input IDs are passed through unchanged.
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = length(aws_vpc_endpoint_route_table_association.this) == 1
    error_message = "Expected exactly one association to be planned when enabled."
  }

  assert {
    condition     = aws_vpc_endpoint_route_table_association.this[0].route_table_id == "rtb-0123456789abcdef0"
    error_message = "route_table_id was not passed through to the association resource."
  }

  assert {
    condition     = aws_vpc_endpoint_route_table_association.this[0].vpc_endpoint_id == "vpce-0123456789abcdef0"
    error_message = "vpc_endpoint_id was not passed through to the association resource."
  }

  assert {
    condition     = output.enabled == true
    error_message = "The `enabled` output should be true when the module is enabled."
  }
}

# ---------------------------------------------------------------------------
# When disabled, no resources are created and the id output is empty.
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_vpc_endpoint_route_table_association.this) == 0
    error_message = "No association resource should be planned when enabled = false."
  }

  assert {
    condition     = output.association_id == ""
    error_message = "association_id should be an empty string when the module is disabled."
  }

  assert {
    condition     = output.enabled == false
    error_message = "The `enabled` output should be false when the module is disabled."
  }
}
