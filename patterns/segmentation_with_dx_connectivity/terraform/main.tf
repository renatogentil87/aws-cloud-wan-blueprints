/* Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 SPDX-License-Identifier: MIT-0 */

# --- patterns/segmentation_with_dx_connectivity/terraform/main.tf ---

# ---------- AWS CLOUD WAN RESOURCES ----------
# Global Network
resource "awscc_networkmanager_global_network" "global_network" {
  provider = awscc.awsccnvirginia

  description = "Global Network - ${var.identifier}"

  tags = [{
    key   = "Name"
    value = "Global Network - ${var.identifier}"
  }]
}

# Core Network
resource "awscc_networkmanager_core_network" "core_network" {
  provider = awscc.awsccnvirginia

  global_network_id = awscc_networkmanager_global_network.global_network.id
  description       = "Core Network - ${var.identifier}"
  policy_document   = data.aws_networkmanager_core_network_policy_document.policy.json

  tags = [{
    key   = "Name"
    value = "Core Network - ${var.identifier}"
  }]
}

# ---------- DIRECT CONNECT GATEWAY ----------
resource "aws_dx_gateway" "dx_gw" {
  provider = aws.awsnvirginia

  name            = "dx-gateway-${var.identifier}"
  amazon_side_asn = var.dx_gateway_asn
}

# Transit VIF on existing DX connection
resource "aws_dx_transit_virtual_interface" "transit_vif" {
  provider = aws.awsnvirginia

  connection_id  = var.dx_connection_id
  dx_gateway_id  = aws_dx_gateway.dx_gw.id
  name           = "transit-vif-${var.identifier}"
  vlan           = var.dx_vlan
  bgp_asn        = var.customer_bgp_asn
  amazon_address = var.dx_amazon_address
  address_family = "ipv4"

  customer_address = var.dx_customer_address
}

# Associate DX Gateway with Cloud WAN Core Network
resource "aws_dx_gateway_association" "dx_to_cloudwan" {
  provider = aws.awsnvirginia

  dx_gateway_id         = aws_dx_gateway.dx_gw.id
  associated_gateway_id = awscc_networkmanager_core_network.core_network.core_network_id

  allowed_prefixes = ["10.0.0.0/8"]
}

# ---------- RESOURCES IN N. VIRGINIA (us-east-1) ----------
module "nvirginia_spoke_vpcs" {
  for_each  = var.nvirginia_spoke_vpcs
  source    = "aws-ia/vpc/aws"
  version   = "= 4.7.3"
  providers = { aws = aws.awsnvirginia }

  name       = each.key
  cidr_block = each.value.cidr_block
  az_count   = each.value.number_azs

  core_network = {
    id  = awscc_networkmanager_core_network.core_network.core_network_id
    arn = awscc_networkmanager_core_network.core_network.core_network_arn
  }
  core_network_routes = {
    workload = "0.0.0.0/0"
  }

  subnets = {
    workload = { netmask = each.value.workload_subnet_netmask }
    core_network = {
      netmask            = each.value.cnetwork_subnet_netmask
      require_acceptance = false

      tags = {
        segment = each.value.segment
      }
    }
  }
}

# ---------- RESOURCES IN CANADA (ca-central-1) ----------
module "canada_spoke_vpcs" {
  for_each  = var.canada_spoke_vpcs
  source    = "aws-ia/vpc/aws"
  version   = "= 4.7.3"
  providers = { aws = aws.awscanada }

  name       = each.key
  cidr_block = each.value.cidr_block
  az_count   = each.value.number_azs

  core_network = {
    id  = awscc_networkmanager_core_network.core_network.core_network_id
    arn = awscc_networkmanager_core_network.core_network.core_network_arn
  }
  core_network_routes = {
    workload = "0.0.0.0/0"
  }

  subnets = {
    workload = { netmask = each.value.workload_subnet_netmask }
    core_network = {
      netmask            = each.value.cnetwork_subnet_netmask
      require_acceptance = false

      tags = {
        segment = each.value.segment
      }
    }
  }
}

# ---------- RESOURCES IN IRELAND (eu-west-1) ----------
module "ireland_spoke_vpcs" {
  for_each  = var.ireland_spoke_vpcs
  source    = "aws-ia/vpc/aws"
  version   = "= 4.7.3"
  providers = { aws = aws.awsireland }

  name       = each.key
  cidr_block = each.value.cidr_block
  az_count   = each.value.number_azs

  core_network = {
    id  = awscc_networkmanager_core_network.core_network.core_network_id
    arn = awscc_networkmanager_core_network.core_network.core_network_arn
  }
  core_network_routes = {
    workload = "0.0.0.0/0"
  }

  subnets = {
    workload = { netmask = each.value.workload_subnet_netmask }
    core_network = {
      netmask            = each.value.cnetwork_subnet_netmask
      require_acceptance = false

      tags = {
        segment = each.value.segment
      }
    }
  }
}
