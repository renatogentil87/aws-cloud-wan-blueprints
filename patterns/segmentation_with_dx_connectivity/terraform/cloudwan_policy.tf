/* Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 SPDX-License-Identifier: MIT-0 */

# --- patterns/segmentation_with_dx_connectivity/terraform/cloudwan_policy.tf ---

data "aws_networkmanager_core_network_policy_document" "policy" {
  core_network_configuration {
    vpn_ecmp_support = true
    asn_ranges       = ["64520-64530"]

    dynamic "edge_locations" {
      for_each = var.aws_regions
      iterator = region

      content {
        location = region.value
      }
    }
  }

  # --- Segments ---
  segments {
    name                          = "prod"
    require_attachment_acceptance = false
    isolate_attachments           = false
  }

  segments {
    name                          = "dev"
    require_attachment_acceptance = false
    isolate_attachments           = true
  }

  segments {
    name                          = "hybrid"
    require_attachment_acceptance = false
    isolate_attachments           = false
  }

  # --- Segment Actions ---
  # Hybrid shares routes with Prod (on-prem reachability for prod workloads)
  segment_actions {
    action     = "share"
    mode       = "attachment-route"
    segment    = "hybrid"
    share_with = ["prod"]
  }

  # Prod shares routes with Hybrid (so on-prem can reach prod VPCs)
  segment_actions {
    action     = "share"
    mode       = "attachment-route"
    segment    = "prod"
    share_with = ["hybrid"]
  }

  # --- Attachment Policies ---
  # VPC attachments tagged with segment name
  attachment_policies {
    rule_number     = 100
    condition_logic = "or"

    conditions {
      type     = "tag-value"
      operator = "equals"
      key      = "segment"
      value    = "prod"
    }

    action {
      association_method = "constant"
      segment            = "prod"
    }
  }

  attachment_policies {
    rule_number     = 200
    condition_logic = "or"

    conditions {
      type     = "tag-value"
      operator = "equals"
      key      = "segment"
      value    = "dev"
    }

    action {
      association_method = "constant"
      segment            = "dev"
    }
  }

  attachment_policies {
    rule_number     = 300
    condition_logic = "or"

    conditions {
      type     = "tag-value"
      operator = "equals"
      key      = "segment"
      value    = "hybrid"
    }

    action {
      association_method = "constant"
      segment            = "hybrid"
    }
  }
}
