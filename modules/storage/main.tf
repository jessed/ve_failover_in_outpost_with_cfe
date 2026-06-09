# Create S3 bucket
resource "aws_s3_bucket" "default" {
  bucket              = var.s3.name
  force_destroy       = var.s3.force_destroy
  tags                = var.f5_common.tags
}

# Upload bigip.conf template to S3 bucket
resource "aws_s3_object" "bigip_conf" {
  bucket              = aws_s3_bucket.default.id
  key                 = "bigip_conf"
  source              = "${path.root}/templates/bigip_common.conf-template"
}

# Upload declarative-onboarding iApp package
resource "aws_s3_object" "do_pkg" {
  bucket              = aws_s3_bucket.default.id
  key                 = "do_pkg"
  source              = "${path.root}/iapps/${var.f5_common.DO_file}"
}

# Upload Cloud-Failover Extension iApp package
resource "aws_s3_object" "cfe_pkg" {
  bucket              = aws_s3_bucket.default.id
  key                 = "cfe_pkg"
  source              = "${path.root}/iapps/${var.f5_common.CFE_file}"
}

# Upload Telemetry-Streaming iApp package
resource "aws_s3_object" "ts_pkg" {
  bucket              = aws_s3_bucket.default.id
  key                 = "ts_pkg"
  source              = "${path.root}/iapps/${var.f5_common.TS_file}"
}

# Upload AS3 iApp package
resource "aws_s3_object" "as3_pkg" {
  bucket              = aws_s3_bucket.default.id
  key                 = "as3_pkg"
  source              = "${path.root}/iapps/${var.f5_common.AS3_file}"
}

# Create S3 bucket acces policy
resource "aws_s3_bucket_policy" "default" {
  bucket              = aws_s3_bucket.default.id
  policy              = data.aws_iam_policy_document.allow_from_ec2.json
}

# Create IAM policy document
data "aws_iam_policy_document" "allow_from_ec2" {
  statement {
    principals {
      type            = "Service"
      identifiers     = [ "ec2.amazonaws.com" ]
    }
    actions = [
      "s3:GetObject",
      "s3:ListBucket", 
    ]
    resources = [
      aws_s3_bucket.default.arn,
      "${aws_s3_bucket.default.arn}/*",
    ]
  }
}
