# analysis.py - runs SQL queries against clinical_trial.db and returns pandas DataFrames
# get_success_rate()         : % of outcomes that were Susceptible, per drug
# get_outcome_distribution() : count of Resistant / Intermediate / Susceptible overall
# get_adverse_events()       : number of adverse events per drug (LEFT JOIN keeps zero-event drugs)
# get_success_rate_by_age_group() : success rate for patients under 40 vs 40 and over
# get_adverse_event_rate()        : adverse events as % of times each drug was given

import sqlite3
import pandas as pd 

def get_success_rate():
    """
    For each drug, count how many times it was given and what percentage of
    those tests came back Susceptible (success). Best drug first.
    Runs Query 2 from queries.sql.

    Parameters: none
    Returns: pandas DataFrame with columns drug_name, times_given,
             times_successful, success_rate (highest success rate first)
    """

    db = sqlite3.connect("clinical_trial.db")
    db.execute("PRAGMA foreign_keys = ON;")
    # Query 2: Success rate per drug (for Plot 1 - bar chart)
    success_rate_query = """
    SELECT "drugs"."name" AS 'drug_name',
    COUNT(*) AS 'times_given',
    SUM(CASE WHEN "outcomes"."result"='Susceptible' THEN 1 ELSE 0 END) AS 'times_successful',
    ROUND(100.0* SUM(CASE WHEN "outcomes"."result"='Susceptible' THEN 1 ELSE 0 END)/COUNT(*),1) AS 'success_rate'
    FROM "outcomes"
    JOIN "drugs" ON "drugs"."drug_id" = "outcomes"."drug_id"
    GROUP BY "drugs"."drug_id"
    ORDER BY "success_rate" DESC;
    """
    success_rate_df = pd.read_sql_query(success_rate_query,db)
    db.close()
    return success_rate_df

def get_outcome_distribution():
    """
    Count how many outcomes in the whole dataset were Resistant,
    Intermediate or Susceptible. Runs Query 6 from queries.sql.

    Parameters: none
    Returns: pandas DataFrame with columns result, count (one row per result)
    """

    db = sqlite3.connect("clinical_trial.db")
    db.execute("PRAGMA foreign_keys = ON;")
    # Query 6: Outcome distribution (for Plot 2 - pie chart)
    outcome_distribution_query = """
    SELECT "result",COUNT(*) AS 'count'
    FROM "outcomes"
    GROUP BY "result";
    """
    outcome_distribution_df = pd.read_sql_query(outcome_distribution_query,db)
    db.close()
    return outcome_distribution_df

def get_adverse_events():
    """
    Count the adverse events reported for each drug. A LEFT JOIN is used so a
    drug with no adverse events still appears, with a count of 0.
    Runs Query 3 from queries.sql.

    Parameters: none
    Returns: pandas DataFrame with columns drug_name, adverse_event_count
             (most events first)
    """

    db = sqlite3.connect("clinical_trial.db")
    db.execute("PRAGMA foreign_keys = ON;")
    # Query 3: Adverse events per drug (for Plot 3 — bar chart)
    adverse_events_query = """
    SELECT "drugs"."name" AS 'drug_name',
    COUNT("adverse_events"."adverse_event_id") AS 'adverse_event_count'
    FROM "drugs"
    LEFT JOIN "adverse_events" ON "adverse_events"."drug_id" = "drugs"."drug_id"
    GROUP BY "drugs"."drug_id"
    ORDER BY "adverse_event_count" DESC;
    """
    adverse_events_df = pd.read_sql_query(adverse_events_query,db)
    db.close()
    return adverse_events_df

def get_success_rate_by_age_group():
    """
    Compare treatment's success rate between patients under 40 and 40 or older.
     Success = the outcome result was 'Susceptible'. Runs Query 4 from queries.sql.
    Parameters: none
    Returns: pandas DataFrame with columns age_group, total_outcomes, successes, success_rate 
    (one row per age group)
    """
    db = sqlite3.connect("clinical_trial.db")
    db.execute("PRAGMA foreign_keys = ON;")
    # Query 4: Success rate by age group (for Plot 4 - bar chart)
    age_group_query = """
    SELECT CASE WHEN "patients"."age" < 40 THEN 'Under 40' ELSE '40 and over' END AS 'age_group', COUNT(*) AS 'total_outcomes',
    SUM(CASE WHEN "outcomes"."result" = 'Susceptible' THEN 1 ELSE 0 END) AS 'successes',
    ROUND(100.0 * SUM(CASE WHEN "outcomes"."result" = 'Susceptible' THEN 1 ELSE 0 END) / COUNT(*), 1) AS 'success_rate'
    FROM "outcomes"
    JOIN "patients" ON "patients"."patient_id" = "outcomes"."patient_id"
    GROUP BY "age_group"
    ORDER BY "age_group" DESC;
    """
    age_group_df = pd.read_sql_query(age_group_query,db)
    db.close()
    return age_group_df

def get_adverse_event_rate():
    """
    For each drug, calculate adverse events as a percentage of how many times that drug was given The counts come from
    Query 5 in queries.sql; the percentage is worked out here with pandas.
    Parameters: none
    Returns: pandas DataFrame with columns drug_name, times_given,adverse_event_count,
    adverse_rate_percent (lowest rate first)
    """
    db = sqlite3.connect("clinical_trial.db")
    db.execute("PRAGMA foreign_keys = ON;")
    #Query 5: Adverse event rate per drug
    adverse_rate_query = """
    SELECT "drugs"."name" AS 'drug_name',
        (SELECT COUNT(*) FROM "outcomes"
        WHERE "outcomes"."drug_id" = "drugs"."drug_id" ) AS 'times_given',
        (SELECT COUNT(*) FROM "adverse_events"
        WHERE "adverse_events"."drug_id" = "drugs"."drug_id") AS 'adverse_event_count'
    FROM "drugs";
    """
    adverse_rate_df = pd.read_sql_query(adverse_rate_query,db)
    db.close()
    adverse_rate_df["adverse_rate_percent"] = round(adverse_rate_df["adverse_event_count"]/adverse_rate_df["times_given"] * 100,1)
    return adverse_rate_df.sort_values("adverse_rate_percent")

if __name__ == "__main__":
    print(get_success_rate())
    print(get_outcome_distribution())
    print(get_adverse_events())
    print(get_success_rate_by_age_group())
    print(get_adverse_event_rate())