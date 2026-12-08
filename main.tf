
variable "db_password" {
  type      = string
  sensitive = true
}

variable "allowed_ssh_cidr" {
  type    = string
  default = "10.0.0.0/24"
}

provider "aws" {
  region = "eu-central-1"
}

resource "aws_s3_bucket" "docs" {
  bucket = "college-docs-prod"
}

resource "aws_s3_bucket_public_access_block" "docs" {
  bucket                  = aws_s3_bucket.docs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "docs" {
  bucket = aws_s3_bucket.docs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_security_group" "web" {
  name        = "web-sg"
  description = "Restricted web server access"

  ingress {
    description = "SSH from trusted network"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "HTTPS access"
    from_port   = 443
    to_port     = 443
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
    Owner       = "admin"
    Environment = "production"
  }
}

resource "aws_db_instance" "main" {
  engine                 = "mysql"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  username               = "admin"
  password               = var.db_password
  publicly_accessible    = false
  storage_encrypted      = true
  skip_final_snapshot    = false
  backup_retention_period = 7
  deletion_protection    = true
  auto_minor_version_upgrade = true

  tags = {
    Owner       = "admin"
    Environment = "production"
  }
}

resource "aws_instance" "web" {
  ami                         = "ami-0abcdef1234567890"
  instance_type               = "t3.micro"
  associate_public_ip_address = false

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = {
    Owner       = "admin"
    Environment = "production"
  }
}
