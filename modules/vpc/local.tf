locals {
  common_tags = tomap({
    "project"     = var.project_name,
    "environment" = var.environment
  })
#   eks_cluster_name = "${var.environment}-${var.project_name}-eks"

  selected_azs = [
    for az in data.aws_availability_zones.available.names :
    az if length(regexall("^[a-z]+-[a-z]+-[0-9][a-z]$", az)) > 0
  ]
  
  # Select only the first 3 standard AZs (ensuring we get a, b, c)

  azs                    = slice(local.selected_azs, 0, var.az_count)
  # existing_az_count    = length(local.selected_azs)
  num_public_subnets       = length(slice(local.selected_azs, 0, var.az_count))
  num_private_subnets      = length(slice(local.selected_azs, 0, var.az_count))
  num_private_data_subnets = length(slice(local.selected_azs, 0, var.az_count)) # Adjust if using specific AZs

  # Total CIDR count
  cidr_count = local.num_public_subnets + local.num_private_subnets + local.num_private_data_subnets

  # Calculate subnet bits for splitting the CIDR block
  subnet_bits = ceil(log(local.cidr_count, 2))
  public_subnets       = [for netnumber in range(0, local.num_public_subnets) : cidrsubnet(var.cidr_block, local.subnet_bits, netnumber)]
  private_subnets      = [for netnumber in range(local.num_public_subnets, local.num_public_subnets + local.num_private_subnets) : cidrsubnet(var.cidr_block, local.subnet_bits, netnumber)]
  private_data_subnets = [for netnumber in range(local.num_public_subnets + local.num_private_subnets, local.cidr_count) : cidrsubnet(var.cidr_block, local.subnet_bits, netnumber)]
}