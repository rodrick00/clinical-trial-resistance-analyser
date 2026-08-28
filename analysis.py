import sqlite3
import pandas as pd 

def get_success_rate():
    db = sqlite3.connect("clinical_trial.db")
    db.execute("PRAGMA foreign_keys = ON;")
    # Query 1: Success rate per drug (for Plot 1 — bar chart)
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
    db = sqlite3.connect("clinical_trial.db")
    db.execute("PRAGMA foreign_keys = ON;")
    # Query 2: Outcome distribution (for Plot 2 — pie chart)
    outcome_distribution_query = """
    SELECT "result",COUNT(*) AS 'count'
    FROM "outcomes"
    GROUP BY "result";
    """
    outcome_distribution_df = pd.read_sql_query(outcome_distribution_query,db)
    db.close()
    return outcome_distribution_df

def get_adverse_events():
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

if __name__ == "__main__":
    print(success_rate_df)
    print(outcome_distribution_df)
    print(adverse_events_df)