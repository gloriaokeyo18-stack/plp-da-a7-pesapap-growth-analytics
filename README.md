
# PesaPap Growth Analytics

## Project Overview

This project analyses simulated PesaPap fintech data to evaluate user activity, transaction performance, customer behaviour, retention and conversion. It uses Python, SQL, SQLite and statistical analysis to generate actionable growth recommendations.

## Dataset

The project uses three generated datasets:

| Table | Description | Primary Key | Foreign Key |
|---|---|---|---|
| users | User registration details, county and acquisition channel | user_id | None |
| transactions | Transaction dates, products and amounts | txn_id | user_id references users |
| experiment | A/B experiment group and conversion outcome | user_id | user_id references users |

The data is generated using `generate_data.py` with a fixed random seed of 77.

## Project Structure

- `generate_data.py` – generates the simulated datasets.
- `sql/queries.sql` – SQL validation and business analysis queries.
- `pesapap_analysis.ipynb` – data preparation, SQL analysis, KPIs, RFM segmentation, cohort retention and A/B experiment analysis.
- `reports/growth_memo.md` – summary of findings, business impact, recommendations and caveats.
- `requirements.txt` – required Python packages.
- `.gitignore` – excludes generated datasets and database files.

## How to Run

1. Clone or download this repository.
2. Install the required packages:

   `pip install -r requirements.txt`

3. Run the data generator:

   `python generate_data.py`

4. Open `pesapap_analysis.ipynb` in Google Colab or Jupyter Notebook.
5. Run the notebook cells from top to bottom.

The notebook creates the SQLite database from the generated CSV files and executes the SQL analysis.

## Key Findings

- 3,000 registered users and 8,263 valid transactions.
- Valid Gross Transaction Value (GTV) of KSh 10,956,778.
- Average Transaction Value (ATV) of KSh 1,326.
- Observed transacting-user rate of 90.53%.
- Hibernating users formed the largest RFM segment at 19.92%.
- Group B achieved a 13.81% conversion rate compared with 10.46% in Group A.

## Headline Recommendation

Prioritise customer re-engagement and retention, particularly among Hibernating and At Risk users. Further evaluate the Group B treatment through a controlled pilot, while improving transaction data validation and monitoring longer-term engagement.

## Important Limitations

The dataset is simulated and does not represent actual PesaPap customer behaviour. Transactions dated before user signup were excluded from behavioural analysis. January and June are incomplete observation periods, and GTV should not be interpreted as company revenue or profit.
