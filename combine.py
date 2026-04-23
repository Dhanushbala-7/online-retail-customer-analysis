import pandas as pd

# Load both sheets
df1 = pd.read_excel("online_retail_II.xlsx", 
                     sheet_name="Year 2009-2010")
df2 = pd.read_excel("online_retail_II.xlsx", 
                     sheet_name="Year 2010-2011")

# Combine
df = pd.concat([df1, df2], ignore_index=True)

# Rename columns for MySQL (no spaces)
df.columns = ['Invoice', 'StockCode', 'Description', 
              'Quantity', 'InvoiceDate', 'Price', 
              'CustomerID', 'Country']

# Check shape
print(f"Total rows: {len(df):,}")
print(f"Columns: {list(df.columns)}")
print(f"Nulls:\n{df.isnull().sum()}")

# Export
df.to_csv("online_retail_clean.csv", index=False)
print("Done. File saved.")