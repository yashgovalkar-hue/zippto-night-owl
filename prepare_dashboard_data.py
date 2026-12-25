# Run once: makes a small data file for the dashboard
import pandas as pd

orders = pd.read_csv("data/orders_clean.csv", parse_dates=["created_ist"])
users = pd.read_csv("data/experiment_assignment.csv")
rider = pd.read_csv("data/cost_rider_by_hour.csv")

orders["hour"] = orders["created_ist"].dt.hour
orders["date"] = orders["created_ist"].dt.date
orders["week"] = (orders["created_ist"] - pd.Timestamp("2026-08-03")).dt.days // 7 + 1

orders = orders.merge(rider, on="hour", how="left")
orders = orders.merge(users[["customer_id", "experiment_group"]], on="customer_id", how="left")

# night store cost: Rs 2300 shared by that store's orders on that night (only after launch)
night = (orders["hour"] < 4) & (orders["created_ist"] >= "2026-09-28")
count = orders[night].groupby(["store_id", "date"])["order_id"].transform("count")
orders["store_cost"] = 0.0
orders.loc[night, "store_cost"] = 2300 / count

orders["margin"] = (0.22 * (orders["gmv"] - orders["discount"]) + orders["delivery_fee"]
                    - orders["rider_cost_per_order"] - 7 - orders["store_cost"])
orders["on_time"] = (orders["delivered_minutes"] <= orders["promised_minutes"]).astype(int)

orders["hour_band"] = pd.cut(orders["hour"], [-1, 3, 11, 17, 23],
                             labels=["00-04 Night", "04-12 Morning", "12-18 Afternoon", "18-24 Evening"])

cols = ["customer_id", "store_id", "city", "week", "hour_band", "experiment_group", "gmv", "margin", "on_time"]
orders[cols].to_csv("dashboard_data.csv.gz", index=False)
print("Saved", len(orders), "rows")
