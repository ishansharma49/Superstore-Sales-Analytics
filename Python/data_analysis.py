"""
Superstore Sales Analytics - Data Analysis Script
This script performs comprehensive data analysis on Superstore sales data
"""

import pandas as pd
import numpy as np
import os
from datetime import datetime
import warnings
warnings.filterwarnings('ignore')

# ============================================================================
# 1. IMPORT LIBRARIES
# ============================================================================
print("="*80)
print("SUPERSTORE SALES ANALYTICS - DATA ANALYSIS")
print("="*80)
print(f"\nAnalysis started at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")

# ============================================================================
# 2. FILE PATH CONFIGURATION
# ============================================================================
# Get the current directory
current_dir = os.path.dirname(os.path.abspath(__file__))
parent_dir = os.path.dirname(current_dir)

# Define paths
dataset_path = os.path.join(parent_dir, 'Dataset', 'Sample - Superstore.csv')
output_dir = os.path.join(current_dir, 'outputs')

# Create outputs directory if it doesn't exist
os.makedirs(output_dir, exist_ok=True)

# ============================================================================
# 3. READ CSV FILE
# ============================================================================
print("Reading dataset...")
try:
    # Try UTF-8 first, then fallback to Latin-1 encoding
    try:
        df = pd.read_csv(dataset_path)
    except UnicodeDecodeError:
        df = pd.read_csv(dataset_path, encoding='latin-1')
    print(f" Dataset loaded successfully from: {dataset_path}")
except FileNotFoundError:
    print(f" Error: Dataset file not found at {dataset_path}")
    print("Please ensure 'Sample - Superstore.csv' is in the Dataset folder")
    exit()

# ============================================================================
# 4. DATA CLEANING AND PREPARATION
# ============================================================================
print("\n" + "="*80)
print("4. DATA CLEANING AND PREPARATION")
print("="*80)

# Normalize column names and remove extra whitespace
original_columns = df.columns.tolist()
df.columns = df.columns.str.strip()
if original_columns != df.columns.tolist():
    print(" Column names normalized")

# Convert date columns to proper datetime objects
for date_col in ['Order Date', 'Ship Date']:
    if date_col in df.columns:
        df[date_col] = pd.to_datetime(df[date_col], errors='coerce')
        print(f" Converted {date_col} to datetime")

# Convert numeric columns to numeric types
numeric_columns = ['Sales', 'Quantity', 'Discount', 'Profit']
for col in numeric_columns:
    if col in df.columns:
        df[col] = pd.to_numeric(df[col], errors='coerce')
        print(f" Converted {col} to numeric")

# Trim text fields
text_columns = df.select_dtypes(include=['object']).columns
for col in text_columns:
    df[col] = df[col].str.strip()

# Report any missing values after conversion
clean_null_df = pd.DataFrame({
    'Column': df.columns,
    'Null_Count': df.isnull().sum(),
    'Null_Percentage': (df.isnull().sum() / len(df) * 100).round(2)
})
print("\nMissing values after cleaning:")
print(clean_null_df)
clean_null_df.to_csv(os.path.join(output_dir, 'post_cleaning_null_values.csv'), index=False)

# Remove exact duplicate rows, if present
initial_rows = len(df)
df = df.drop_duplicates()
duplicates_removed = initial_rows - len(df)
if duplicates_removed > 0:
    print(f" Removed {duplicates_removed} duplicate rows")
else:
    print(" No duplicate rows found during cleaning")

# ============================================================================
# 5. DATASET SHAPE AND BASIC INFO
# ============================================================================
print("\n" + "="*80)
print("5. DATASET SHAPE AND DIMENSIONS")
print("="*80)

shape_info = {
    'Total Rows': df.shape[0],
    'Total Columns': df.shape[1],
    'Data Size (MB)': df.memory_usage(deep=True).sum() / 1024**2
}

print(f"\nDataset Shape: {df.shape[0]} rows × {df.shape[1]} columns")
print(f"Memory Usage: {shape_info['Data Size (MB)']:.2f} MB")
print(f"\nColumn Names:")
for idx, col in enumerate(df.columns, 1):
    print(f"  {idx:2d}. {col}")

# Save shape info
with open(os.path.join(output_dir, 'shape_info.txt'), 'w') as f:
    f.write("DATASET SHAPE AND INFO\n")
    f.write("="*50 + "\n")
    f.write(f"Total Rows: {shape_info['Total Rows']}\n")
    f.write(f"Total Columns: {shape_info['Total Columns']}\n")
    f.write(f"Data Size: {shape_info['Data Size (MB)']:.2f} MB\n")

# ============================================================================
# 5. DATA TYPES AND INFO
# ============================================================================
print("\n" + "="*80)
print("5. DATA TYPES AND COLUMN INFORMATION")
print("="*80)

print("\nColumn Data Types:")
print(df.dtypes)

# Save to CSV
df.dtypes.to_csv(os.path.join(output_dir, 'data_types.csv'))

# Detailed info
print("\nDataFrame Info:")
df.info()

# Save detailed info
with open(os.path.join(output_dir, 'dataframe_info.txt'), 'w') as f:
    df.info(buf=f)

# ============================================================================
# 6. NULL VALUES ANALYSIS
# ============================================================================
print("\n" + "="*80)
print("6. NULL VALUES ANALYSIS")
print("="*80)

null_data = {
    'Column': df.columns,
    'Null_Count': df.isnull().sum(),
    'Null_Percentage': (df.isnull().sum() / len(df) * 100).round(2)
}

null_df = pd.DataFrame(null_data)
print("\n", null_df)

# Save null values analysis
null_df.to_csv(os.path.join(output_dir, 'null_values_analysis.csv'), index=False)

if null_df['Null_Count'].sum() == 0:
    print("\n Great! No null values found in the dataset")
else:
    print(f"\n Warning: {null_df['Null_Count'].sum()} null values found")

# ============================================================================
# 7. DUPLICATE VALUES ANALYSIS
# ============================================================================
print("\n" + "="*80)
print("7. DUPLICATE VALUES ANALYSIS")
print("="*80)

total_duplicates = df.duplicated().sum()
duplicate_rows = df[df.duplicated(keep=False)]

print(f"\nTotal Duplicate Rows: {total_duplicates}")
print(f"Percentage of Duplicates: {(total_duplicates/len(df)*100):.2f}%")

if total_duplicates > 0:
    print(f"\nFirst few duplicate rows:")
    print(duplicate_rows.head(10))
    duplicate_rows.to_csv(os.path.join(output_dir, 'duplicate_rows.csv'), index=False)
else:
    print("\n No duplicate rows found in the dataset")

# ============================================================================
# 8. STATISTICAL SUMMARY
# ============================================================================
print("\n" + "="*80)
print("8. STATISTICAL SUMMARY")
print("="*80)

print("\nNumerical Columns Statistics:")
stats_df = df.describe()
print(stats_df)

# Save statistics
stats_df.to_csv(os.path.join(output_dir, 'statistical_summary.csv'))

print("\nAdditional Statistics:")
additional_stats = {
    'Column': df.select_dtypes(include=[np.number]).columns,
    'Variance': df.select_dtypes(include=[np.number]).var(),
    'Skewness': df.select_dtypes(include=[np.number]).skew(),
    'Kurtosis': df.select_dtypes(include=[np.number]).kurtosis()
}

additional_stats_df = pd.DataFrame(additional_stats)
print(additional_stats_df)
additional_stats_df.to_csv(os.path.join(output_dir, 'additional_statistics.csv'), index=False)

# ============================================================================
# 9. CATEGORICAL DATA ANALYSIS
# ============================================================================
print("\n" + "="*80)
print("9. CATEGORICAL DATA ANALYSIS")
print("="*80)

categorical_cols = df.select_dtypes(include=['object']).columns

for col in categorical_cols:
    print(f"\n{col} - Unique Values: {df[col].nunique()}")
    print(df[col].value_counts().head(10))

# Save categorical data
with open(os.path.join(output_dir, 'categorical_analysis.txt'), 'w') as f:
    for col in categorical_cols:
        f.write(f"\n{col}\n")
        f.write("="*50 + "\n")
        f.write(f"Unique Values: {df[col].nunique()}\n")
        f.write(f"\nValue Counts:\n{df[col].value_counts()}\n\n")

# ============================================================================
# 10. GROUPBY ANALYSIS
# ============================================================================
print("\n" + "="*80)
print("10. GROUPBY ANALYSIS")
print("="*80)

# Group by Region
print("\n--- Sales by Region ---")
region_sales = df.groupby('Region')['Sales'].agg(['sum', 'mean', 'count']).round(2)
print(region_sales)
region_sales.to_csv(os.path.join(output_dir, 'sales_by_region.csv'))

# Group by Category
print("\n--- Sales by Category ---")
category_sales = df.groupby('Category')['Sales'].agg(['sum', 'mean', 'count']).round(2)
print(category_sales)
category_sales.to_csv(os.path.join(output_dir, 'sales_by_category.csv'))

# Group by Segment
print("\n--- Sales by Segment ---")
segment_sales = df.groupby('Segment')['Sales'].agg(['sum', 'mean', 'count']).round(2)
print(segment_sales)
segment_sales.to_csv(os.path.join(output_dir, 'sales_by_segment.csv'))

# Group by Sub-Category
print("\n--- Sales by Sub-Category (Top 10) ---")
subcategory_sales = df.groupby('Sub-Category')['Sales'].agg(['sum', 'mean', 'count']).sort_values('sum', ascending=False).head(10).round(2)
print(subcategory_sales)
subcategory_sales.to_csv(os.path.join(output_dir, 'sales_by_subcategory.csv'))

# Profit Analysis
print("\n--- Profit Analysis by Region ---")
region_profit = df.groupby('Region')['Profit'].agg(['sum', 'mean', 'min', 'max']).round(2)
print(region_profit)
region_profit.to_csv(os.path.join(output_dir, 'profit_by_region.csv'))

# ============================================================================
# 11. CORRELATION ANALYSIS
# ============================================================================
print("\n" + "="*80)
print("11. CORRELATION ANALYSIS")
print("="*80)

# Select only numeric columns
numeric_df = df.select_dtypes(include=[np.number])

print("\nCorrelation Matrix:")
correlation_matrix = numeric_df.corr()
print(correlation_matrix)

# Save correlation matrix
correlation_matrix.to_csv(os.path.join(output_dir, 'correlation_matrix.csv'))

# Find highly correlated pairs
print("\nHighly Correlated Pairs (|correlation| > 0.7):")
for i in range(len(correlation_matrix.columns)):
    for j in range(i+1, len(correlation_matrix.columns)):
        if abs(correlation_matrix.iloc[i, j]) > 0.7:
            col1 = correlation_matrix.columns[i]
            col2 = correlation_matrix.columns[j]
            corr_value = correlation_matrix.iloc[i, j]
            print(f"{col1} <-> {col2}: {corr_value:.3f}")

# ============================================================================
# 12. PROFIT AND LOSS ANALYSIS
# ============================================================================
print("\n" + "="*80)
print("12. PROFIT AND LOSS ANALYSIS")
print("="*80)

total_sales = df['Sales'].sum()
total_profit = df['Profit'].sum()
profit_margin = (total_profit / total_sales * 100) if total_sales != 0 else 0

print(f"\nTotal Sales: ${total_sales:,.2f}")
print(f"Total Profit: ${total_profit:,.2f}")
print(f"Profit Margin: {profit_margin:.2f}%")

# Loss-making products
loss_products = df[df['Profit'] < 0].groupby('Product Name')['Profit'].sum().sort_values().head(10)
print("\n--- Top 10 Loss-Making Products ---")
print(loss_products)
loss_products.to_csv(os.path.join(output_dir, 'loss_making_products.csv'))

# ============================================================================
# 13. SUMMARY STATISTICS
# ============================================================================
print("\n" + "="*80)
print("13. OVERALL SUMMARY")
print("="*80)

summary = {
    'Metric': [
        'Total Records',
        'Total Columns',
        'Total Sales',
        'Total Profit',
        'Profit Margin (%)',
        'Unique Regions',
        'Unique Categories',
        'Unique Segments',
        'Date Range',
        'Average Order Value'
    ],
    'Value': [
        f"{len(df):,}",
        f"{len(df.columns)}",
        f"${total_sales:,.2f}",
        f"${total_profit:,.2f}",
        f"{profit_margin:.2f}%",
        f"{df['Region'].nunique()}",
        f"{df['Category'].nunique()}",
        f"{df['Segment'].nunique()}",
        f"{df['Order Date'].min() if 'Order Date' in df.columns else 'N/A'} to {df['Order Date'].max() if 'Order Date' in df.columns else 'N/A'}",
        f"${df['Sales'].mean():,.2f}"
    ]
}

summary_df = pd.DataFrame(summary)
print("\n", summary_df.to_string(index=False))
summary_df.to_csv(os.path.join(output_dir, 'summary_statistics.csv'), index=False)

# ============================================================================
# 14. SAVE FULL PROCESSED DATA
# ============================================================================
print("\n" + "="*80)
print("14. SAVING OUTPUTS")
print("="*80)

# Save processed data
df.to_csv(os.path.join(output_dir, 'processed_data.csv'), index=False)
print(f" Processed data saved to: {output_dir}/processed_data.csv")

# Save first few rows
df.head(20).to_csv(os.path.join(output_dir, 'sample_data.csv'), index=False)
print(f" Sample data saved to: {output_dir}/sample_data.csv")

# ============================================================================
# 15. COMPLETION SUMMARY
# ============================================================================
print("\n" + "="*80)
print("ANALYSIS COMPLETE!")
print("="*80)
print(f"\n All outputs saved to: {output_dir}")
print(f"\nGenerated Files:")
output_files = os.listdir(output_dir)
for idx, file in enumerate(output_files, 1):
    file_size = os.path.getsize(os.path.join(output_dir, file)) / 1024
    print(f"  {idx:2d}. {file} ({file_size:.2f} KB)")

print(f"\nAnalysis completed at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
print("="*80)


#-------------------------------------------
import pandas as pd

file_path = r"C:\Users\Lenovo\OneDrive\Desktop\Superstore Sales Analytics\Dataset\Sample - Superstore.csv"

# Try different encodings
encodings = ["utf-8", "cp1252", "latin1", "ISO-8859-1"]

df = None

for enc in encodings:
    try:
        df = pd.read_csv(file_path, encoding=enc)
        print(f"✅ File loaded successfully using {enc} encoding")
        break
    except UnicodeDecodeError:
        print(f"❌ Failed with {enc}")

if df is None:
    raise Exception("Could not read the CSV file with any supported encoding.")

# -------------------------
# DATA CLEANING
# -------------------------

# Clean column names
df.columns = df.columns.str.strip()

# Remove duplicate rows
df = df.drop_duplicates()

# Remove extra spaces from text columns
for col in df.select_dtypes(include="object").columns:
    df[col] = df[col].astype(str).str.strip()

# Convert dates
df["Order Date"] = pd.to_datetime(df["Order Date"], errors="coerce")
df["Ship Date"] = pd.to_datetime(df["Ship Date"], errors="coerce")

# Convert numeric columns
numeric_cols = ["Sales", "Quantity", "Discount", "Profit"]

for col in numeric_cols:
    df[col] = pd.to_numeric(df[col], errors="coerce")

# Save cleaned CSV
output_path = r"your\path\to\Sample_Superstore_Cleaned.csv"

df.to_csv(output_path, index=False, encoding="utf-8")

print("\n✅ Cleaning Completed Successfully!")
print(f"📁 Cleaned file saved at:\n{output_path}")
print(df.head())