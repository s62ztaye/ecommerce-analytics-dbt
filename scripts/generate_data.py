"""Generate synthetic e-commerce + subscription data (fixed seed).

Writes seed CSVs into ../seeds/. Deterministic: re-running produces
identical files, so every number in analysis.md is reproducible.
"""
import csv
import os
import random
from datetime import date, timedelta

SEED = 42
random.seed(SEED)

OUT = os.path.join(os.path.dirname(__file__), "..", "seeds")
os.makedirs(OUT, exist_ok=True)

COUNTRIES = ["DE", "DE", "DE", "AT", "NL", "FR", "IL"]
CHANNELS = ["organic", "paid_search", "social", "referral", "email"]
SEGMENTS = ["consumer", "consumer", "consumer", "business"]

PRODUCTS = [
    # product_id, name, category, price_cents, cost_cents
    (1, "Wireless Headphones", "electronics", 12999, 7200),
    (2, "Smart Watch", "electronics", 24999, 14800),
    (3, "USB-C Dock", "electronics", 8999, 4600),
    (4, "Ergonomic Chair", "home_office", 34999, 21000),
    (5, "Standing Desk", "home_office", 54999, 33800),
    (6, "Monitor Light Bar", "home_office", 7999, 3900),
    (7, "Yoga Mat Pro", "fitness", 4999, 2100),
    (8, "Resistance Bands Set", "fitness", 2999, 1100),
    (9, "Smart Water Bottle", "fitness", 3999, 1750),
    (10, "Organic Coffee Beans 1kg", "grocery", 2499, 1320),
    (11, "Protein Bars 12-pack", "grocery", 3499, 1980),
    (12, "Herbal Tea Collection", "grocery", 1999, 940),
]

PLANS = {"basic": 999, "pro": 1999, "premium": 3999}  # monthly, cents


def daterange(start: date, end: date) -> date:
    return start + timedelta(days=random.randint(0, (end - start).days))


def write_csv(name, header, rows):
    path = os.path.join(OUT, name)
    with open(path, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"{name}: {len(rows)} rows")


# --- customers -------------------------------------------------------------
customers = []
for cid in range(1, 2001):
    signup = daterange(date(2023, 1, 1), date(2025, 6, 30))
    customers.append([
        cid,
        signup.isoformat(),
        random.choice(COUNTRIES),
        random.choice(CHANNELS),
        random.choice(SEGMENTS),
        signup.isoformat(),  # updated_at
    ])
write_csv("raw_customers.csv",
          ["customer_id", "signup_date", "country", "acquisition_channel",
           "segment", "updated_at"], customers)

# --- products --------------------------------------------------------------
write_csv("raw_products.csv",
          ["product_id", "product_name", "category", "price_cents", "cost_cents"],
          PRODUCTS)

# --- orders ----------------------------------------------------------------
# Channel quality differs on purpose: referral/email customers order more
# often and refund less, so channel analysis shows a real signal.
channel_weight = {"organic": 1.0, "paid_search": 0.8, "social": 0.6,
                  "referral": 1.5, "email": 1.3}
refund_rate = {"organic": 0.05, "paid_search": 0.07, "social": 0.11,
               "referral": 0.03, "email": 0.04}

orders = []
oid = 1
for cid, signup, country, channel, segment, _ in customers:
    signup_d = date.fromisoformat(signup)
    n_orders = max(0, int(random.gauss(4.2 * channel_weight[channel], 3)))
    for _ in range(n_orders):
        order_date = daterange(max(signup_d, date(2024, 1, 1)), date(2025, 12, 31))
        if order_date < signup_d:
            continue
        product = random.choice(PRODUCTS)
        qty = random.choices([1, 2, 3], weights=[0.78, 0.17, 0.05])[0]
        gross = product[3] * qty
        discount = random.choices([0, 0.1, 0.2], weights=[0.7, 0.2, 0.1])[0]
        amount = int(gross * (1 - discount))
        r = random.random()
        if r < refund_rate[channel]:
            status = "refunded"
        elif r < refund_rate[channel] + 0.02:
            status = "cancelled"
        else:
            status = "completed"
        orders.append([oid, cid, product[0], order_date.isoformat(), qty,
                       amount, status])
        oid += 1
random.shuffle(orders)
write_csv("raw_orders.csv",
          ["order_id", "customer_id", "product_id", "order_date", "quantity",
           "amount_cents", "status"], orders)

# --- subscriptions ---------------------------------------------------------
subs = []
sub_customers = random.sample(customers, 1200)
for sid, (cid, signup, *_rest) in enumerate(sub_customers, start=1):
    plan = random.choices(list(PLANS), weights=[0.5, 0.35, 0.15])[0]
    start = daterange(max(date.fromisoformat(signup), date(2024, 1, 1)),
                      date(2025, 9, 30))
    # premium churns least, basic most
    monthly_churn = {"basic": 0.045, "pro": 0.03, "premium": 0.018}[plan]
    churned_on = None
    cursor = start
    while cursor < date(2025, 12, 31):
        cursor += timedelta(days=30)
        if random.random() < monthly_churn:
            churned_on = cursor
            break
    subs.append([sid, cid, plan, PLANS[plan], start.isoformat(),
                 churned_on.isoformat() if churned_on else "",
                 "churned" if churned_on else "active"])
write_csv("raw_subscriptions.csv",
          ["subscription_id", "customer_id", "plan", "monthly_price_cents",
           "started_on", "churned_on", "status"], subs)

print("Done. Seed:", SEED)

# --- sessions (web funnel) -------------------------------------------------
# One row per session. Funnel: session -> add_to_cart -> checkout -> purchase.
# Conversion quality differs by channel, mirroring order behaviour.
funnel_rates = {  # channel: (cart, checkout|cart, purchase|checkout)
    "organic": (0.22, 0.55, 0.62),
    "paid_search": (0.26, 0.52, 0.58),
    "social": (0.15, 0.42, 0.45),
    "referral": (0.30, 0.62, 0.70),
    "email": (0.34, 0.66, 0.72),
}
sessions = []
sid = 1
for cid, signup, country, channel, segment, _ in customers:
    n_sessions = max(1, int(random.gauss(9, 5)))
    for _ in range(n_sessions):
        sdate = daterange(max(date.fromisoformat(signup), date(2024, 1, 1)),
                          date(2025, 12, 31))
        cart_r, checkout_r, purchase_r = funnel_rates[channel]
        added = random.random() < cart_r
        checkout = added and random.random() < checkout_r
        purchased = checkout and random.random() < purchase_r
        sessions.append([sid, cid, sdate.isoformat(), channel,
                         str(added).lower(), str(checkout).lower(),
                         str(purchased).lower()])
        sid += 1
write_csv("raw_sessions.csv",
          ["session_id", "customer_id", "session_date", "channel",
           "added_to_cart", "started_checkout", "purchased"], sessions)

# --- marketing spend (monthly, per channel) --------------------------------
spend = []
base_spend = {"organic": 40000, "paid_search": 850000, "social": 520000,
              "referral": 120000, "email": 90000}  # cents per month
for year in (2024, 2025):
    for month in range(1, 13):
        growth = 1 + 0.012 * ((year - 2024) * 12 + month)
        seasonal = 1.35 if month in (11, 12) else 1.0
        for channel, base in base_spend.items():
            amount = int(base * growth * seasonal * random.uniform(0.9, 1.1))
            spend.append([f"{year}-{month:02d}-01", channel, amount])
write_csv("raw_marketing_spend.csv",
          ["month", "channel", "spend_cents"], spend)
