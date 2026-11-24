region                 = "us-east-1"      # TODO: AWS region
vpc_name               = "CHANGEME-vpc"   # TODO: VPC name
vpc_cidr               = "10.0.0.0/16"    # TODO: VPC CIDR block
enable_nat_gateway     = true             # TODO: create NAT gateway(s)
single_nat_gateway     = false            # TODO: use one shared NAT gateway
one_nat_gateway_per_az = true             # TODO: one NAT gateway per AZ
num_azs_to_use         = 2                # TODO: number of AZs to use
