# the role Redshift uses to reach S3
resource "aws_iam_role" "redshift" {
  name = "redshift-retail-poc-s3"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "redshift.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# what the role may do: read and write this bucket only
resource "aws_iam_role_policy" "s3" {
  name = "bucket-access"
  role = aws_iam_role.redshift.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:ListBucket", "s3:GetBucketLocation", "s3:GetObject", "s3:PutObject"]
      Resource = [aws_s3_bucket.data.arn, "${aws_s3_bucket.data.arn}/*"]
    }]
  })
}

resource "aws_redshift_cluster" "poc" {
  cluster_identifier = "redshift-retail-poc"
  node_type          = "rg.large"
  cluster_type       = "single-node"
  database_name      = "dev"

  master_username        = "awsuser"
  manage_master_password = true # AWS keeps the password in Secrets Manager

  iam_roles            = [aws_iam_role.redshift.arn]
  default_iam_role_arn = aws_iam_role.redshift.arn # used by IAM_ROLE default

  publicly_accessible = false
  encrypted           = true
  skip_final_snapshot = true # no paid backup left after destroy
}
