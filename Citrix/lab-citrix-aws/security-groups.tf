resource "aws_security_group" "dc01" {
  name   = "lab-dc01-sg"
  vpc_id = aws_vpc.lab.id

  ingress {
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    cidr_blocks = ["10.0.10.0/24"]
  }
  ingress {
    from_port   = 88
    to_port     = 88
    protocol    = "tcp"
    cidr_blocks = ["10.0.10.0/24"]
  }
  ingress {
    from_port   = 389
    to_port     = 389
    protocol    = "tcp"
    cidr_blocks = ["10.0.10.0/24"]
  }
  ingress {
    from_port   = 445
    to_port     = 445
    protocol    = "tcp"
    cidr_blocks = ["10.0.10.0/24"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "cc01" {
  name   = "lab-cc01-sg"
  vpc_id = aws_vpc.lab.id
  # Aucun ingress. Le Cloud Connector sort vers Citrix Cloud en 443.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "vda01" {
  name   = "lab-vda01-sg"
  vpc_id = aws_vpc.lab.id

  ingress {
    from_port       = 1494
    to_port         = 1494
    protocol        = "tcp"
    security_groups = [aws_security_group.cc01.id]
  }
  ingress {
    from_port       = 2598
    to_port         = 2598
    protocol        = "tcp"
    security_groups = [aws_security_group.cc01.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}