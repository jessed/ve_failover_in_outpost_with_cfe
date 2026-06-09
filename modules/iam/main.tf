# IAM role policy

# Create IAM role policy
resource "local_file" "iam_role_policy" {
  content                 = templatefile("${path.root}/templates/${var.iam.role_file}", {
    EXTERNAL_ID           = var.iam.external_id
  })
  filename                = "${path.root}/work_tmp/${var.iam.role_file}"
}

# Create IAM Policy
resource "aws_iam_policy" "iam_policy" {
  name                    = var.iam.role_policy
  policy                  = file("${path.root}/templates/${var.iam.policy_file}")
}

# Create IAM role
resource "aws_iam_role" "iam_role" {
  name                    = var.iam.role_name
  assume_role_policy      = local_file.iam_role_policy.content
  force_detach_policies   = true

  tags = {
    "Name"                = var.iam.role_name
  }
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "policy_attach" {
  role                    = aws_iam_role.iam_role.name
  policy_arn              = aws_iam_policy.iam_policy.arn
}


# Create bigip instance profile
resource "aws_iam_instance_profile" "instance_profile" {
  name                    = var.iam.instance_profile_name
  role                    = aws_iam_role.iam_role.name
}
