# aws-redshift-retail-analytics

A small POC to test Amazon Redshift (provisioned, single node `ra3.large`).

```
CSV files -> S3 -> COPY -> Redshift -> analysis -> UNLOAD -> S3
```

No Serverless, Glue or Spark. No AWS keys or passwords in any file.

**Status:** Terraform upload is ready. Nothing has been created in AWS.

## Data

Source: [synthetic-retail-orders](https://huggingface.co/datasets/saisatyapavanpanduvanka/synthetic-retail-orders)
(synthetic, CC0-1.0). `orders_raw.csv` is not used.

| File | Rows | Columns |
|---|---|---|
| `customers.csv` | 500 | customer_id, first_name, last_name, email, city, state, signup_date |
| `products.csv` | 20 | product_id, product_name, category, price |
| `orders_clean.csv` | 5,000 | order_id, customer_id, product_id, quantity, order_date, status |

## Upload to S3 with Terraform

Create the bucket, set `S3_BUCKET` in `.env`, then run from the project folder:

```powershell
terraform -chdir=terraform init
```

```powershell
terraform -chdir=terraform apply
```

This creates `customers/`, `products/` and `orders/` in the bucket, one file in each,
so each `COPY` loads only its own file. The bucket must be in `us-east-1`.
`src/hf_to_s3.py` does the same upload straight from Hugging Face; use one or the other.

## Plan

Anything that creates or deletes an AWS resource is confirmed first.

| # | Step | Creates in AWS |
|---|---|---|
| 1 | Repo structure and README | nothing |
| 2 | IAM role for COPY/UNLOAD, limited to this bucket (bucket is provided) | IAM role |
| 3 | Cluster: `ra3.large`, 1 node, encrypted, not publicly accessible | cluster |
| 4 | Create tables | tables |
| 5 | `COPY` and row count checks (500 / 20 / 5,000) | |
| 6 | Top products, revenue by city, top 10 customers, orders by status | |
| 7 | Materialized view for the sales report | view |
| 8 | `UNLOAD` the report to `s3://<bucket>/reports/` | S3 objects |
| 9 | Check `SYS_LOAD_ERROR_DETAIL` and `SYS_QUERY_HISTORY` | |
| 10 | Read-only user with no access to `customers.email` | database user |
| 11 | Delete the cluster (no final snapshot), role and S3 objects | deletes |

SQL is run in Redshift Query Editor v2, so no inbound network access is needed.

### Table design

| Table | Distribution | Sort key | Reason |
|---|---|---|---|
| `customers` | `ALL` | `customer_id` | small dimension |
| `products` | `ALL` | `product_id` | small dimension |
| `orders` | `KEY (customer_id)` | `order_date` | fact table, filtered by date |

On a single node with 5,000 rows these keys will not change performance
noticeably. They show the design choice.

Revenue is `quantity * price`, excluding cancelled orders.

The read-only user gets column-level `SELECT` on `customers`, leaving out `email`.

## Estimated cost (us-east-1, on demand)

| Item | Price | POC cost |
|---|---|---|
| `ra3.large`, 1 node | about $0.543 per hour | 3 h: $1.63, 8 h: $4.34, 24 h: $13.03 |
| Redshift managed storage | about $0.024 per GB-month | under $0.01 |
| S3 storage and requests | | under $0.01 |

Left running for a month, the node costs about $396. Pausing the cluster stops
the compute charge; storage is still billed. Step 11 ends all charges from this
POC, provided no snapshot is kept.

Prices come from third-party listings, not from AWS directly. Check the
[Redshift pricing page](https://aws.amazon.com/redshift/pricing) for your region
before creating the cluster.
