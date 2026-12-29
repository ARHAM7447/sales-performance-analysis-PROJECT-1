import pandas as pd

# ===== TASK 1: Data load karna =====
df = pd.read_csv("store_sales_data.csv")
print(df.head())

# ===== TASK 2: Data ko samajhna =====
print(df.shape)          # rows, columns
print(df.columns)        # column names
df.info()                # data types
print(df.describe())     # numbers ka summary

# ===== TASK 3: Data check karna =====
print("Missing values:\n", df.isnull().sum())
print("Duplicate rows:", df.duplicated().sum())

# ===== TASK 4: Data cleaning =====
df = df.drop_duplicates()
for col in ["Order Date", "Ship Date", "Sales Date", "Date of Birth"]:
    df[col] = pd.to_datetime(df[col], format="%d-%m-%Y")

# ===== TASK 5: Naye columns banana =====
df["Order Year"] = df["Order Date"].dt.year
df["Order Month"] = df["Order Date"].dt.month
df["Delivery Days"] = (df["Ship Date"] - df["Order Date"]).dt.days

# ===== TASK 6: Main KPIs =====
total_sales = df["Sales"].sum()
total_profit = df["Profit"].sum()
print("Total Sales:", round(total_sales, 2))
print("Total Profit:", round(total_profit, 2))
print("Total Orders:", df["Order ID"].nunique())
print("Total Quantity:", df["Quantity"].sum())
print("Profit Margin %:", round(total_profit / total_sales * 100, 2))


# ===== TASK 7: Group-wise analysis =====
def summary(column):
    result = df.groupby(column)[["Sales", "Profit", "Quantity"]].sum()
    result["Margin %"] = result["Profit"] / result["Sales"] * 100
    return result.sort_values("Sales", ascending=False).round(2)


category = summary("Category of Goods")
sub_category = summary("Sub-Category")
state = summary("State")
print(category)
print(sub_category.head(10))
print(state)
print(summary("City Type"))
print(summary("Outlet Type"))
print(summary("Segment"))

# ===== TASK 8: Time analysis =====
yearly = df.groupby("Order Year")[["Sales", "Profit"]].sum().round(2)
monthly = df.groupby(["Order Year", "Order Month"])[["Sales", "Profit"]].sum().round(2)
print(yearly)
print(monthly)

# ===== TASK 9: Discount aur delivery =====
df["Discount Group"] = pd.cut(
    df["Discount"],
    bins=[-0.01, 0.10, 0.20, 0.30, 0.40, 0.50],
    labels=["0-10%", "11-20%", "21-30%", "31-40%", "41-50%"],
)
discount = df.groupby("Discount Group", observed=True)[["Sales", "Profit"]].mean().round(2)
print(discount)
print(df.groupby("Ship Mode")["Delivery Days"].mean().round(2))

# ===== TASK 10: Files save karna =====
df.to_csv("cleaned_sales.csv", index=False)
category.to_csv("category_summary.csv")
state.to_csv("state_summary.csv")
monthly.to_csv("monthly_summary.csv")
print("Project ka Pandas part complete!")