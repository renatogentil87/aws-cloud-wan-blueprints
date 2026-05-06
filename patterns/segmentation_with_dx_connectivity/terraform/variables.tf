/* Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 SPDX-License-Identifier: MIT-0 */

# --- patterns/segmentation_with_dx_connectivity/terraform/variables.tf ---

variable "identifier" {
  type        = string
  description = "Project Identifier, used as identifier when creating resources."
  default     = "cloudwan-segmentation-dx"
}

variable "aws_regions" {
  type        = map(string)
  description = "AWS Regions for Cloud WAN edge locations."
  default = {
    nvirginia = "us-east-1"
    canada    = "ca-central-1"
    ireland   = "eu-west-1"
  }
}

# Direct Connect configuration
variable "dx_gateway_asn" {
  type        = number
  description = "ASN for the Direct Connect Gateway."
  default     = 64512
}

variable "dx_connection_id" {
  type        = string
  description = "Existing Direct Connect connection ID for Transit VIF creation."
}

variable "dx_vlan" {
  type        = number
  description = "VLAN ID for the Transit Virtual Interface."
  default     = 100
}

variable "customer_bgp_asn" {
  type        = number
  description = "Customer-side BGP ASN for the Transit VIF."
  default     = 65001
}

variable "dx_amazon_address" {
  type        = string
  description = "Amazon-side BGP peering IP (CIDR notation)."
  default     = "169.254.100.1/30"
}

variable "dx_customer_address" {
  type        = string
  description = "Customer-side BGP peering IP (CIDR notation)."
  default     = "169.254.100.2/30"
}

# VPC definitions per region
variable "nvirginia_spoke_vpcs" {
  type        = any
  description = "VPCs to create in us-east-1."
  default = {
    "prod-us-east-1" = {
      segment                 = "prod"
      number_azs              = 2
      cidr_block              = "10.0.0.0/16"
      workload_subnet_netmask = 24
      cnetwork_subnet_netmask = 28
    }
    "dev-us-east-1" = {
      segment                 = "dev"
      number_azs              = 2
      cidr_block              = "10.1.0.0/16"
      workload_subnet_netmask = 24
      cnetwork_subnet_netmask = 28
    }
  }
}

variable "canada_spoke_vpcs" {
  type        = any
  description = "VPCs to create in ca-central-1."
  default = {
    "prod-ca-central-1" = {
      segment                 = "prod"
      number_azs              = 2
      cidr_block              = "10.10.0.0/16"
      workload_subnet_netmask = 24
      cnetwork_subnet_netmask = 28
    }
    "dev-ca-central-1" = {
      segment                 = "dev"
      number_azs              = 2
      cidr_block              = "10.11.0.0/16"
      workload_subnet_netmask = 24
      cnetwork_subnet_netmask = 28
    }
  }
}

variable "ireland_spoke_vpcs" {
  type        = any
  description = "VPCs to create in eu-west-1."
  default = {
    "prod-eu-west-1" = {
      segment                 = "prod"
      number_azs              = 2
      cidr_block              = "10.20.0.0/16"
      workload_subnet_netmask = 24
      cnetwork_subnet_netmask = 28
    }
    "dev-eu-west-1" = {
      segment                 = "dev"
      number_azs              = 2
      cidr_block              = "10.21.0.0/16"
      workload_subnet_netmask = 24
      cnetwork_subnet_netmask = 28
    }
  }
}
