provider "aws" {
  region = "us-east-1"
}

locals {
  # the bucket name comes from the .env file
  bucket = regex("S3_BUCKET=(\\S+)", file("../.env"))[0]
}
