from pathlib import Path
from urllib.request import urlretrieve

URL = "https://huggingface.co/datasets/saisatyapavanpanduvanka/synthetic-retail-orders/resolve/main/"
Path("data").mkdir(exist_ok=True)

for file in ["customers.csv", "products.csv", "orders_clean.csv"]:
    urlretrieve(URL + file, "data/" + file)
    print("downloaded", file)
