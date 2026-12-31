# aws-redshift-retail-analytics

A small Amazon Redshift POC.

```
Hugging Face -> data/ -> S3 -> COPY -> Redshift -> analysis -> UNLOAD -> S3
```

| Folder | What is in it |
|---|---|
| `src/` | downloads the 3 CSV files |
| `terraform/` | S3 bucket and files, IAM role, Redshift cluster |
| `sql/` | tables, load, analysis, report, checks, read-only user |

Data: [synthetic-retail-orders](https://huggingface.co/datasets/saisatyapavanpanduvanka/synthetic-retail-orders)
(synthetic, CC0-1.0): 500 customers, 20 products, 5,000 orders.

## Run it (PowerShell, from the project folder)

Copy `.env.example` to `.env` and fill it in. If you use another bucket name,
change it in `sql/02_load.sql` and `sql/04_report.sql` too.

Load `.env` into the terminal:

```powershell
Get-Content .env | Where-Object { $_ -match '^\w+=' } | ForEach-Object { $name, $value = $_ -split '=', 2; Set-Item "env:$name" $value.Trim() }
```

Download the data:

```powershell
python src/download_data.py
```

Create everything (**the cluster costs money from this moment**):

```powershell
terraform -chdir=terraform init
```

```powershell
terraform -chdir=terraform apply
```

If the bucket already exists and is yours, import it before `apply`:

```powershell
terraform -chdir=terraform import aws_s3_bucket.data $env:S3_BUCKET
```

Then open Redshift Query Editor v2 and run the files in `sql/` in order.

## Delete everything

This also deletes the bucket and all files in it, including the report.

```powershell
terraform -chdir=terraform destroy
```

## Cost

`rg.large`, 1 node, us-east-1: about $0.38 per hour (third-party listing; check the
[pricing page](https://aws.amazon.com/redshift/pricing)).

## Notes

- A cluster made in the console may be registered with the Glue Data Catalog and
  refuse deletion. Deregister it first:
  `aws redshift modify-lakehouse-configuration --cluster-identifier redshift-retail-poc --lakehouse-registration Deregister`
- Query Editor v2 needs its own IAM permission for the console user.
