provider "aws" {
  region = "us-east-1"
}

# On réutilise le rôle existant avec SSM
data "aws_iam_instance_profile" "lab" {
  name = "SL-Lab-Roles"
}