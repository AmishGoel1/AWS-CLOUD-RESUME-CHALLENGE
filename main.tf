terraform {
  required_version = "~>1.17"

  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~>6.75"
    }
  }
}

provider "aws" {
  region = "ca-west-1"
}

resource "aws_s3_bucket" "cloud-resume-bucket" {
    bucket = "amish-cloud-resume-bucket"

}

resource "aws_s3_bucket_public_access_block" "cloud-resume-bucket-pab" {
  bucket = aws_s3_bucket.cloud-resume-bucket.id
  block_public_acls = true
  block_public_policy = true
  ignore_public_acls = true
  restrict_public_buckets = true
  
}

resource "aws_s3_bucket_ownership_controls" "cloud-resume-bucket-onership-controls" {
  bucket = aws_s3_bucket.cloud-resume-bucket.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cloud-resume-bucker-sse" {
  bucket = aws_s3_bucket.cloud-resume-bucket.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_versioning" "cloud-resume-bucket-versioning" {
  bucket = aws_s3_bucket.cloud-resume-bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

data "aws_iam_policy_document" "s3_tls_only" {
  statement {
    sid = "DenyInsecureTransport"
    effect = "Deny"
    actions = ["s3:*"]
    resources = [
        aws_s3_bucket.cloud-resume-bucket.arn,
        "${aws_s3_bucket.cloud-resume-bucket.arn}/*"
        ]
    principals {
      type = "*"
      identifiers = ["*"]
    }
    condition {
      test = "Bool"
      variable = "aws:SecureTransport"
      values = [ "false" ]
    }
  }
}

resource "aws_s3_bucket_policy" "cloud-resume-bucket-policy" {
  bucket = aws_s3_bucket.cloud-resume-bucket.id
  policy = data.aws_iam_policy_document.s3_tls_only.json
}