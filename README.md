# Clinical Trial Resistance Analyser

This is a SQLite + Python project analyzing antibiotic resistance patterns from a mock clinical trial dataset. My project tracks 10 patients across 5 antibiotics, records every drug outcome which is Resistant / Intermediate / Susceptible and adverse event, and answers one core clinical question: when a patient's infection resists one drug, how often do they get switched to a different drug within 30 days and which drugs actually work best?

![Success rate per drug](plots/success_rate_per_drug.png)
![Outcome distribution](plots/outcome_distribution.png)
![Adverse events per drug](plots/adverse_events_per_drug.png)

## How to run it
Just clone the repo, install the required packages, and run the main
script:
1. Clone this repo
2. Install dependencies: `pip install pandas matplotlib`
3. Run: `python main.py`
This rebuilds the database from `schema.sql` and regenerates all 3 plots into `plots/`.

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
- **adverse_events** — one row per adverse reaction: patient, drug,event type, date
Plus one view, **`high_risk_patients`** — wraps a `GROUP BY` + `HAVING` query (patients with 2+ resistant results) so I don't have to retype that logic every time.

## What each plot shows
- **Success rate per drug (bar):** for each drug, what percentage of the times it was given actually resulted in a Susceptible outcome (meaning the drug worked and the bacteria didn't survive the drug). The bar chart just lines up all 5 drugs side by side so you can see at a glance which ones tend to actually work and which ones don't.Drugs are sorted highest success rate first, so the best-performing drug is the tallest bar on the left.
- **Outcome distribution (pie):** looking at all 32 outcome records in the whole project together — not broken down by drug or patient — what fraction came back Resistant, Intermediate, or Susceptible overall. I chose pie chart because it's the right shape for showing parts of one whole — like "40% of all tests project-wide came back Susceptible" — not a comparison between separate categories like the bar charts are.
- **Adverse events per drug (bar):** how many adverse-event reports are linked to each drug. Every drug appears on this chart even if it has zero reported events, since I used LEFT JOIN which guarantees every drug appears, even the safe ones with nothing to report show which maatters because a drug with no adverse events is itself a meaningful result, not something to hide.

## Key Queries

**The centerpiece — Drug X → Y within 30 days.** This is the query the whole project is really built around: if a patient's infection turned out resistant to one drug, did doctors switch them to a different drug within the next 30 days? To answer that, I had to compare a patient's own rows against each other — so I joined the `outcomes` table to itself (`o1` and `o2`, two "copies" of the same table, one playing the resistant result, one playing the drug given afterward).
I built it in two passes on purpose, not all at once. First without any date restriction at all — just to make sure the join itself was matching up real patient pairs correctly before I added anything more complicated. Once that looked right, I added the actual 30-day window using `julianday()` to work out the number of days between the two dates.
To actually prove the date filter was doing something — not just sitting there looking correct — I deliberately planted two "trap" cases in my mock data: patients who were resistant to one drug, then given a different drug, but over 70 days later. Before adding the filter, those two showed up in the results like everyone else. After adding it, they disappeared. That was the moment I actually trusted the query was right.

## Tech Stack
SQLite3, Python (`sqlite3`, `pandas`, `matplotlib`)

## What I learned
This project taught me more about *why* SQL behaves the way it does than about syntax — most of my mistakes weren't typos, they were wrong assumptions I didn't know I was making until a query returned something that didn't add up.
**`PRAGMA foreign_keys = ON` doesn't persist.** It's a per-connection setting, not saved inside the `.db` file — every new terminal session and every new Python `sqlite3.connect()` needs its own PRAGMA line.
**Self-joins need aliases for a real reason, not just convention.** Once `outcomes` and `drugs` were each joined twice, the plain table name became genuinely ambiguous. I also learned the dangerous version of this bug: keeping an alias's name the same while quietly changing what it's joined to produces no error at all — just silently wrong labels on otherwise-correct data.
**Dates need to be `TEXT`, not `NUMERIC`, for `julianday()` to work**
**My own mock data almost broke the `high_risk_patients` view.** When I built the "2+ resistant results" view, every patient in my data had exactly 1 — the view would've correctly returned zero rows. I added two more deliberate resistant outcomes so the view had real patients to find, the same way I'd already learned to build deliberate cases for the date-filter query.