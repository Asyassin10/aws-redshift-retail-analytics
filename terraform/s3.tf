resource "aws_s3_bucket" "data" {
  bucket        = local.bucket
  force_destroy = true # destroy also deletes the files inside
}

# one folder per table, one file in each
resource "aws_s3_object" "csv" {
  for_each = {
    customers = "customers.csv"
    products  = "products.csv"
    orders    = "orders_clean.csv"
  }

  bucket = aws_s3_bucket.data.bucket
  key    = "${each.key}/${each.value}"
  source = "../data/${each.value}"
}
