provider "aws" {
  region = "us-east-1"
}

locals {
  bucket = regex("S3_BUCKET=(\\S+)", file("../.env"))[0]

  files = {
    customers = "customers.csv"
    products  = "products.csv"
    orders    = "orders_clean.csv"
  }
}

resource "aws_s3_object" "csv" {
  for_each = local.files

  bucket = local.bucket
  key    = "${each.key}/${each.value}"
  source = "../data/${each.value}"
}
