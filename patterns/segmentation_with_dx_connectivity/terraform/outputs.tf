/* Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 SPDX-License-Identifier: MIT-0 */

# --- patterns/segmentation_with_dx_connectivity/terraform/outputs.tf ---

output "cloud_wan" {
  description = "AWS Cloud WAN resources."
  value = {
    global_network = awscc_networkmanager_global_network.global_network.global_network_id
    core_network   = awscc_networkmanager_core_network.core_network.core_network_id
  }
}

output "dx_gateway" {
  description = "Direct Connect Gateway."
  value = {
    id  = aws_dx_gateway.dx_gw.id
    asn = aws_dx_gateway.dx_gw.amazon_side_asn
  }
}

output "vpcs" {
  description = "VPCs created."
  value = {
    nvirginia = { for k, v in module.nvirginia_spoke_vpcs : k => v.vpc_attributes.id }
    canada    = { for k, v in module.canada_spoke_vpcs : k => v.vpc_attributes.id }
    ireland   = { for k, v in module.ireland_spoke_vpcs : k => v.vpc_attributes.id }
  }
}
