data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

module "vpc" {
  source = "./modules/vpc"

  project_name       = var.project_name
  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
  availability_zone  = var.availability_zone
}

module "security_group" {
  source = "./modules/security-group"

  project_name     = var.project_name
  vpc_id           = module.vpc.vpc_id
  allowed_ssh_cidr = var.allowed_ssh_cidr
}

module "iam" {
  source = "./modules/iam"

  project_name = var.project_name
}

module "ecr" {
  source = "./modules/ecr"

  project_name = var.project_name
}

module "ec2" {
  source = "./modules/ec2"

  project_name         = var.project_name
  ami_id               = data.aws_ami.amazon_linux.id
  instance_type        = var.instance_type
  subnet_id            = module.vpc.public_subnet_id
  security_group_id    = module.security_group.security_group_id
  instance_profile_name = module.iam.instance_profile_name
  key_name              = var.key_name
}

module "jenkins" {
  source = "./modules/jenkins"

  project_name        = var.project_name
  vpc_id              = module.vpc.vpc_id
  subnet_id           = module.vpc.public_subnet_id
  ami_id              = data.aws_ami.amazon_linux.id
  allowed_ssh_cidr    = var.allowed_ssh_cidr
  allowed_jenkins_cidr  = var.allowed_ssh_cidr
  key_name            = var.key_name
  instance_type       = "t3.small"
}