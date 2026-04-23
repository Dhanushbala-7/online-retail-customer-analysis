import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

# Load data
df = pd.read_csv('cohort_data.csv')

# Set cohort_month as index
df.set_index('cohort_month', inplace=True)

# Drop M0 — it's always 100%, not useful in heatmap
cohort_size = df['M0']
df_pct = df.drop(columns=['M0'])

# Build heatmap
plt.figure(figsize=(16, 10))

sns.heatmap(
    df_pct,
    annot=True,
    fmt='.1f',
    cmap='YlOrRd_r',
    vmin=0,
    vmax=60,
    linewidths=0.5,
    cbar_kws={'label': 'Retention Rate (%)'}
)

plt.title(
    'Customer Cohort Retention Analysis\nOnline Retail II (2009-2011)',
    fontsize=16,
    fontweight='bold',
    pad=20
)
plt.xlabel('Months Since First Purchase', fontsize=12)
plt.ylabel('Cohort Month', fontsize=12)
plt.xticks(rotation=0)
plt.yticks(rotation=0)
plt.tight_layout()
plt.savefig('cohort_heatmap.png', dpi=150, bbox_inches='tight')
plt.show()

print("Heatmap saved.")