locals {
  prefix = "finops"
}

resource "aws_key_pair" "grafana" {
  key_name   = "${local.prefix}-grafana"
  public_key = file(var.public_key_path)
}

resource "aws_security_group" "grafana" {
  name        = "${local.prefix}-grafana-sg"
  description = "Allow Grafana and SSH access"

  ingress {
    description = "Grafana UI"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Project = "finops"
    Name    = "${local.prefix}-grafana-sg"
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "grafana" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t2.micro"
  key_name               = aws_key_pair.grafana.key_name
  vpc_security_group_ids = [aws_security_group.grafana.id]

  user_data = <<-USERDATA
    #!/bin/bash
    apt-get update -y
    apt-get install -y apt-transport-https software-properties-common wget

    wget -q -O /usr/share/keyrings/grafana.key https://apt.grafana.com/gpg.key
    echo "deb [signed-by=/usr/share/keyrings/grafana.key] https://apt.grafana.com stable main" \
      > /etc/apt/sources.list.d/grafana.list

    apt-get update -y
    apt-get install -y grafana

    systemctl daemon-reload
    systemctl enable grafana-server
    systemctl start grafana-server
  USERDATA

  tags = {
    Project = "finops"
    Name    = "${local.prefix}-grafana"
  }
}

resource "aws_eip" "grafana" {
  instance = aws_instance.grafana.id
  domain   = "vpc"

  tags = {
    Project = "finops"
    Name    = "${local.prefix}-grafana-eip"
  }
}
