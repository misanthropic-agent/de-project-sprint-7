"""Генератор фейковых данных для слоя STG.

Формирует CSV-файлы по каждой таблице stg в каталоге fakedata/:
    customers.csv, channels.csv, campaigns.csv, orders.csv, order_items.csv

Запуск:
    uv run src/scripts/fakedata.py
"""

import csv
import random
from datetime import date, timedelta
from pathlib import Path

from faker import Faker

SEED = 42
random.seed(SEED)
fake = Faker()
Faker.seed(SEED)

OUTPUT_DIR = Path(__file__).resolve().parents[2] / "src" / "fakedata"

CUSTOMERS_COUNT = 100
CHANNELS_COUNT = 4
CAMPAIGNS_COUNT = 10
ORDERS_COUNT = 600

REGIONS = ["North", "South", "East", "West", "Central"]
SEGMENTS = ["new", "regular", "vip"]
ORDER_STATUSES = ["completed", "cancelled", "returned"]
CHANNELS = [
    (1, "Email", "digital"),
    (2, "Social", "digital"),
    (3, "TV", "offline"),
    (4, "Search Ads", "digital"),
]
PRODUCTS = [
    "T-Shirt", "Jeans", "Sneakers", "Jacket", "Hat",
    "Backpack", "Watch", "Sunglasses", "Hoodie", "Dress",
]

CAMPAIGN_START = date(2025, 1, 1)
CAMPAIGN_END_LIMIT = date(2025, 12, 31)


def random_date(start: date, end: date) -> date:
    return start + timedelta(days=random.randint(0, (end - start).days))


def write_csv(filename: str, header: list[str], rows: list[tuple]) -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    path = OUTPUT_DIR / filename
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(header)
        writer.writerows(rows)
    print(f"{path}: {len(rows)} rows")


def gen_customers() -> list[tuple]:
    rows = []
    for customer_id in range(1, CUSTOMERS_COUNT + 1):
        signup_dt = random_date(date(2023, 1, 1), date(2025, 6, 30))
        rows.append((
            customer_id,
            fake.name(),
            signup_dt.isoformat(),
            random.choice(REGIONS),
            random.choice(SEGMENTS),
        ))
    return rows


def gen_campaigns() -> list[tuple]:
    rows = []
    for campaign_id in range(1, CAMPAIGNS_COUNT + 1):
        start_dt = random_date(CAMPAIGN_START, date(2025, 9, 30))
        end_dt = start_dt + timedelta(days=random.randint(30, 90))
        rows.append((
            campaign_id,
            fake.catch_phrase(),
            random.choice(CHANNELS)[0],
            start_dt.isoformat(),
            end_dt.isoformat(),
            round(random.uniform(10_000, 500_000), 2),
        ))
    return rows


def gen_orders(campaigns: list[tuple], customers: list[tuple]) -> list[tuple]:
    campaign_periods = {
        c[0]: (date.fromisoformat(c[3]), date.fromisoformat(c[4]))
        for c in campaigns
    }
    signup_dates = {
        c[0]: date.fromisoformat(c[2])
        for c in customers
    }
    rows = []
    for order_id in range(1, ORDERS_COUNT + 1):
        customer_id = random.randint(1, CUSTOMERS_COUNT)
        signup_dt = signup_dates[customer_id]
        # заказ не может быть оформлен раньше регистрации клиента
        eligible = [
            (cid, start, end)
            for cid, (start, end) in campaign_periods.items()
            if end >= signup_dt
        ]
        campaign_id, start_dt, end_dt = random.choice(eligible)
        order_dt = random_date(max(start_dt, signup_dt), end_dt)
        rows.append((
            order_id,
            order_dt.isoformat(),
            customer_id,
            campaign_id,
            None,  # order_amount заполним после генерации позиций
            random.choices(ORDER_STATUSES, weights=[80, 12, 8])[0],
        ))
    return rows


def gen_order_items(orders: list[tuple]) -> tuple[list[tuple], dict[int, float]]:
    # у каждого заказа есть хотя бы одна позиция
    rows = []
    order_amounts: dict[int, float] = {}
    order_item_id = 1
    for order in orders:
        order_id = order[0]
        for _ in range(random.randint(1, 5)):
            quantity = random.randint(1, 5)
            price = round(random.uniform(5, 500), 2)
            rows.append((
                order_item_id,
                order_id,
                random.randint(1, len(PRODUCTS)),
                random.choice(PRODUCTS),
                quantity,
                price,
            ))
            order_item_id += 1
            order_amounts[order_id] = round(
                order_amounts.get(order_id, 0) + quantity * price, 2
            )
    return rows, order_amounts


def main() -> None:
    customers = gen_customers()
    write_csv(
        "customers.csv",
        ["customer_id", "customer_name", "signup_dt", "region", "customer_segment"],
        customers,
    )
    write_csv(
        "channels.csv",
        ["channel_id", "channel_name", "channel_type"],
        CHANNELS[:CHANNELS_COUNT],
    )

    campaigns = gen_campaigns()
    write_csv(
        "campaigns.csv",
        ["campaign_id", "campaign_name", "channel_id", "start_dt", "end_dt", "budget"],
        campaigns,
    )

    orders = gen_orders(campaigns, customers)
    order_items, order_amounts = gen_order_items(orders)
    orders = [
        (*o[:4], order_amounts[o[0]], o[5])
        for o in orders
    ]
    write_csv(
        "orders.csv",
        ["order_id", "order_dt", "customer_id", "campaign_id", "order_amount", "order_status"],
        orders,
    )
    write_csv(
        "order_items.csv",
        ["order_item_id", "order_id", "product_id", "product_name", "quantity", "price"],
        order_items,
    )


if __name__ == "__main__":
    main()
    