# Zippto Night Owl: are late-night orders making or losing money?

India AI Open, Round 2, Data Analyst (Build).

## Answer in short
Night orders since launch lose about Rs 21.52 each, while day orders earn about Rs 97.17 (refunds not subtracted).
Free delivery raised night orders per user by about 14.9%, but the lift faded to about 0% by week 8.

## Files
| File | What it does |
|---|---|
| `01_data_cleaning.ipynb` | Cleans the raw orders (340,249 rows to 316,981 delivered orders) |
| `questions.sql` | The business questions answered in MySQL |
| `02_experiment.ipynb` | Free delivery against control |

## How to run
1. Put the dataset files in a folder named `data`.
2. `pip install pandas notebook scipy matplotlib sqlalchemy pymysql`
3. Run `01_data_cleaning.ipynb`, then `02_experiment.ipynb`.
4. Load the tables into MySQL and run `questions.sql`.
