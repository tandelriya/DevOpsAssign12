data "aws_ami" "ubuntu" {
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  owners = ["099720109477"]
}

resource "aws_security_group" "devops_sg" {
  name        = "devops_sg"
  description = "Allow SSH, HTTP, and Docker Swarm ports"

  ingress { from_port = 22,   to_port = 22,   protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 80,   to_port = 80,   protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 2377, to_port = 2377, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 7946, to_port = 7946, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 7946, to_port = 7946, protocol = "udp", cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 4789, to_port = 4789, protocol = "udp", cidr_blocks = ["0.0.0.0/0"] }

  egress { from_port = 0, to_port = 0, protocol = "-1", cidr_blocks = ["0.0.0.0/0"] }

  tags = { Name = "DevOps SG" }
}

resource "aws_instance" "swarm_nodes" {
  for_each = toset(["manager", "workerA"])
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"
  key_name      = var.key_name
  security_groups = [aws_security_group.devops_sg.name]
  tags = { Name = each.key }
}

resource "aws_eip" "eips" {
  for_each = aws_instance.swarm_nodes
  instance = each.value.id
  tags = { Name = "${each.key}-EIP" }
}
