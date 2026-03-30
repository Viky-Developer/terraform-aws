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
  instance_type = "t3.micro"

  tags = {
    Name = "learn-terraform"
  }
}