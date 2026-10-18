# Clinical Trial Resistance Analyser

This is a small SQLite + Python project that looks at antibiotic resistance in a made-up clinical trial. It follows 22 fictional patients across 8 antibiotics, with 66 test results and 18 adverse events, and tries to answer two questions:
1. When a patient's infection turns out to be resistant to a drug, how often do they get switched to a different drug within 30 days?
2. Which drugs actually work best, and which ones cause the most side effects?

Every test result is Resistant, Intermediate or Susceptible. I first built this while learning SQL, then came back and upgraded it: more data, two new queries, a fourth plot, and a database you can rebuild from scratch with one command.

> All the data here is fictional. Nothing in this repo is real patient data or medical advice. More on that in [About the data](#about-the-data).

## What it produces

![Success rate per drug](plots/success_rate_per_drug.png)
![Outcome distribution](plots/outcome_distribution.png)
![Adverse events per drug](plots/adverse_events_per_drug.png)
![Success rate by age group](plots/age_group_success.png)

## How to run it

1. Clone this repo
2. Install the packages: `pip install pandas matplotlib`
3. Build the database: `python setup_database.py`
4. Run the analysis: `python main.py`

Step 3 deletes `clinical_trial.db` and rebuilds it from `schema.sql`, so you can change the data in `schema.sql` and rebuild whenever you like. Step 4 prints every query result and saves 4 plots into `plots/`. The repo already includes a built `clinical_trial.db`, so if you only want to look around you can skip step 3.

## What's in the repo

| File | What it does |
|---|---|
| `schema.sql` | Creates the 4 tables, inserts all the mock data and creates the `high_risk_patients` view |
| `setup_database.py` | Deletes the old database and rebuilds it from `schema.sql` |
| `queries.sql` | Every query in the project, with comments explaining each one |
| `analysis.py` | Runs the queries from Python and returns pandas DataFrames |
| `visualise.py` | Turns those DataFrames into the 4 plots |
| `main.py` | Runs everything: prints the tables, then makes the plots |
| `clinical_trial.db` | The built database |
| `plots/` | The 4 saved charts |

## The Clinical Background
Antibiotic susceptibility testing works by exposing a bacterial sample to a drug and measuring the response, using one of two methods:
- **Disk diffusion** — measures the **zone of inhibition** (`zone_mm`): how much bacteria-free space forms around the drug. Bigger zone = the drug is working.
- **Broth dilution** — measures the **MIC** (`mic_value`), the minimum drug concentration needed to stop growth. Lower MIC = the drug is working.

Both feed into one final call: **Resistant**, **Intermediate**, or **Susceptible** — the `result` column that every query in this project is built around.

## Database Design
In my schema I have four tables. `patients` and `drugs` have no dependencies, so they're created first. `outcomes` and `adverse_events` each reference both, so they're created last:
- **patients** — patient_id, name, age, condition
- **drugs** — drug_id, name, class, target_bacteria
- **outcomes** — one row per drug administration: patient, drug, date, zone_mm/mic_value (nullable — not every test uses both methods), result
- **adverse_events** — one row per adverse reaction: patient, drug, event type, date

```
patients --< outcomes >-- drugs
patients --< adverse_events >-- drugs
```

Read `--<` as "one on the left, many on the right": one patient can have many outcomes, and one drug can appear in many outcomes. Both `outcomes` and `adverse_events` link back to `patients` and `drugs`.

Plus one view, **`high_risk_patients`** — wraps a `GROUP BY` + `HAVING` query (patients with 2+ resistant results) so I don't have to retype that logic every time. It's created in `schema.sql`, so it gets rebuilt with the database.

## What each plot shows

- **Success rate per drug (bar):** for each drug, the percentage of times it was tested that came back Susceptible, meaning the drug worked. They're sorted best first, so the tallest bar is on the left. Meropenem is on top (7 out of 7) and ciprofloxacin is at the bottom (3 out of 12, so 25%).
- **Outcome distribution (pie):** all 66 outcome records together, not split by drug or patient. About 53% came back Susceptible, 35% Resistant and 12% Intermediate. I used a pie chart because it shows parts of one whole, which is different from the bar charts that compare separate categories.
- **Adverse events per drug (bar):** how many side effects were reported for each drug. Every drug appears, even one with none. Meropenem has 0, so its label is there with no bar. I used a `LEFT JOIN` for this, and a drug with nothing reported is a result too.
- **Success rate by age group (bar):** patients under 40 compared with patients 40 and over. Under 40 came out at 50.0% (30 tests) and 40 and over at 55.6% (36 tests). The y-axis runs from 0 to 100 so the gap isn't exaggerated. With this little data, a 5.6-point gap shouldn't be read as a real difference.

## Key queries

**The centerpiece: Drug X to Y within 30 days.** This is the query the whole project is built around. If a patient's infection turned out resistant to one drug, did they get a different drug within the next 30 days? To answer it I had to compare a patient's own rows against each other, so I joined the `outcomes` table to itself (`o1` and `o2`, two "copies" of the same table: one playing the resistant result, the other playing the drug given afterwards).

I built it in two passes on purpose. The first pass had no date restriction at all, just to check the join was matching real pairs. Then I added the 30-day window using `julianday()` to work out the number of days between the two dates. In the current data, 19 patients have at least one Resistant result, and 15 of them were given a different drug within 30 days (20 resistance-then-switch pairs in total). The other 4 weren't.

To prove the date filter was really doing something, I planted "trap" cases in the mock data: patients who were resistant to one drug and given a different one more than 70 days later. Without the filter they showed up with everyone else, and with it they disappeared. When I expanded the data I added one more trap. Patient 16 is resistant to ciprofloxacin and doesn't get linezolid until 74 days later. The unfiltered query finds 50 pairs and the 30-day one finds 20, so the filter is clearly removing things.

**Success rate by age group.** The `patients` table has ages but no age-group column, so I made one while the query runs, using `CASE`: under 40 gets the label "Under 40" and everyone else gets "40 and over". `GROUP BY` then splits the outcomes into those two piles, `COUNT(*)` counts the tests in each, and `SUM(CASE ...)` counts the Susceptible ones. Dividing and multiplying by 100 gives the percentage. It counts **tests**, not patients, because one patient can have several tests. Each group has 11 patients, but one has 30 tests and the other has 36.

**Adverse event rate per drug.** A raw count of side effects is unfair, because a drug that's given more often will have more of them. So I wanted events divided by how many times the drug was given. The catch is that those two numbers live in two different tables. The obvious fix is to join both tables onto `drugs`, but that multiplies the rows: ciprofloxacin has 12 tests and 5 events, so the join makes 60 rows and counts both as 60. A drug with no events (meropenem) vanishes completely. Instead I used two subqueries in the `SELECT`, each asking one small question per drug, so nothing gets multiplied and every drug stays in the results. The percentage is worked out in pandas. Meropenem comes out lowest at 0.0% and ciprofloxacin highest at 41.7%.

## About the data

All of the patients, test results and adverse events are fictional. I made them up for practice, so they're not real patient data and shouldn't be used for anything clinical.

I also built some deliberate test cases into the data to check that my queries behave:

- patients aged exactly 39 and 40, to check the age-group cut-off
- a drug with no adverse events (meropenem), to check that the `LEFT JOIN` and the subqueries keep it in the results
- a patient switched to a new drug 74 days after a resistant result, to check that the 30-day filter leaves it out
- a drug given to a patient before their resistant result, to check the filter ignores backwards dates

Because I set the data up this way, the numbers in the plots reflect how I built it, not what these drugs are really like. Meropenem having a perfect score and no side effects is just how I set it up. In real life it isn't free of side effects.

## What this can and can't tell you

- **The data is small and fictional.** Changing one test result moves a group's percentage by several points. When I added more records, the age-group gap went from 12.5 points to 5.6, which shows how unstable small numbers are.
- **"Success" only means Susceptible.** Intermediate counts as not a success. Some studies treat it differently.
- **The age cut-off of 40 is my choice.** It isn't a medical rule.
- **The adverse event rate is approximate.** An adverse event is linked to a drug and a patient, but not to one specific test, so events divided by tests is only a rough rate.
- **The 30-day query checks that a different drug was given, not that it worked.** One patient was switched to vancomycin and then turned out resistant to that too.

## Tech stack
SQLite3, Python (`sqlite3`, `pandas`, `matplotlib`)

## What I learned
This project taught me more about *why* SQL behaves the way it does than about syntax — most of my mistakes weren't typos, they were wrong assumptions I didn't know I was making until a query returned something that didn't add up.

**`PRAGMA foreign_keys = ON` doesn't persist.** It's a per-connection setting, not saved inside the `.db` file — every new terminal session and every new Python `sqlite3.connect()` needs its own PRAGMA line.

**Self-joins need aliases for a real reason, not just convention.** Once `outcomes` and `drugs` were each joined twice, the plain table name became genuinely ambiguous. I also learned the dangerous version of this bug: keeping an alias's name the same while quietly changing what it's joined to produces no error at all — just silently wrong labels on otherwise-correct data.

**Dates need to be `TEXT`, not `NUMERIC`, for `julianday()` to work**

**My own mock data almost broke the `high_risk_patients` view.** When I built the "2+ resistant results" view, every patient in my data had exactly 1 — the view would've correctly returned zero rows. I added two more deliberate resistant outcomes so the view had real patients to find, the same way I'd already learned to build deliberate cases for the date-filter query.

**Joining two "many" tables multiplies the rows.** Joining `outcomes` and `adverse_events` onto `drugs` turned 12 tests and 5 events into 60 rows. I only noticed because 60 didn't match the 12 I already trusted. Now I compare a new number against one I know before believing it.

**Single quotes and double quotes are not interchangeable.** `GROUP BY 'age_group'` put every row in one pile, and `HAVING 'resistant_count' >= 2` returned every patient. Neither gave an error. Single quotes are text values, and double quotes are names of tables and columns.

**`COUNT(*)` after a `LEFT JOIN` counts the placeholder row.** For a drug with no events it said 1 instead of 0. Counting a column from the right-hand table (`COUNT("adverse_events"."adverse_event_id")`) skips the empty row.

**`100` and `100.0` give different answers.** With a plain 100, SQLite divides whole numbers and drops the decimals, so I got 43.0 instead of 43.8.

**Editing `schema.sql` doesn't change the database.** The `.db` file is a separate thing, so after any change to the schema I have to run `setup_database.py` again before testing.
