import urllib.request
import boto3

URL = "https://huggingface.co/datasets/saisatyapavanpanduvanka/synthetic-retail-orders/resolve/main/"
FILES = {"customers": "customers.csv", "products": "products.csv", "orders": "orders_clean.csv"}

for line in open(".env"):
    if line.startswith("S3_BUCKET="):
        bucket = line.split("=")[1].strip()

s3 = boto3.client("s3")

for table, file in FILES.items():
    data = urllib.request.urlopen(URL + file).read()
    s3.put_object(Bucket=bucket, Key=f"{table}/{file}", Body=data)
    print("uploaded", file)
