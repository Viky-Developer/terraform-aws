provider "aws" {
  region = "us-east-1"
}

data "aws_ami" "ubuntu" {

  # Give me the latest version of the AMI
  most_recent = true

  # This is like a search condition
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  # The architecture 'i386,x86_64' of the specified instance type
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  # Only fetch AMIs created by AWS
  owners = ["amazon"]
}

# Create EC2 Instance
# resource block declares a resource type and resource name
resource "aws_instance" "my_server" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type

  vpc_security_group_ids = [module.vpc.default_security_group_id]
  subnet_id              = module.vpc.private_subnets[0]

  tags = {
    Name = var.instance_name
  }
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.19.0"

  name = "my-vpc"

  # CIDR range: 10.0.0.0 → 10.0.255.255 (65,536 IP Address)
  cidr = "10.0.0.0/16"

  azs = ["us-east-1a", "us-east-1b"]

  # Used for backend services (DB, internal APIs)
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24"]

  # Allows private subnet instances → internet access
  enable_nat_gateway = false

  # Enables site-to-site VPN
  enable_vpn_gateway = false

  # It enables DNS hostnames for resources inside the VPC like ex: ip-10-0-1-25.ec2.internal
  enable_dns_hostnames = true
}