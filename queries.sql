--Core analytical queries run against clinical_trial.db

-- Query 1a: Drug X to Y query, step 1 (no date filter)
-- Finds every patient who was resistant to one drug and later has a
-- record of a different drug, with no restriction on how far apart
-- the two events happened. Built first, deliberately, to sanity-check
-- the join logic
SELECT "patients"."name" AS 'patient_name',d1."name" AS 'resistant_to',d2."name" AS 'given_next',
o1."date_administered" AS 'resistant_date',o2."date_administered" AS 'given_date'
FROM "outcomes" o1
JOIN "outcomes" o2 ON o1."patient_id" = o2."patient_id"
JOIN "patients" ON "patients"."patient_id" = o1."patient_id"
JOIN "drugs" d1 ON d1."drug_id" = o1."drug_id"
JOIN "drugs" d2 ON d2."drug_id" = o2."drug_id"
WHERE o1."result" = 'Resistant' AND o1."drug_id"!=o2."drug_id";

-- Query 1b: Drug X to Y query, final (within 30 days) — CENTERPIECE QUERY
-- Same logic as above, with one added condition: the second drug must
-- have been given after the resistant result, within a 30-day window.
-- This is the real analytical question the project is built around:
-- did clinicians switch a patient to a new drug soon after resistance
-- was detected? Confirmed correct by comparing to Query 1a — control
-- cases placed 74+ days apart, and one backwards-dated case, both
-- correctly disappear once this filter is applied.
SELECT "patients"."name" AS 'patient_name',d1."name" AS 'resistant_to',d2."name" AS 'given_next',
o1."date_administered" AS 'resistant_date',o2."date_administered" AS 'given_date',
CAST(julianday(o2."date_administered") - julianday(o1."date_administered") AS INTEGER) AS 'days_apart'
FROM "outcomes" o1
JOIN "outcomes" o2 ON o1."patient_id" = o2."patient_id"
JOIN "patients" ON "patients"."patient_id" = o1."patient_id"
JOIN "drugs" d1 ON d1."drug_id" = o1."drug_id"
JOIN "drugs" d2 ON d2."drug_id" = o2."drug_id"
WHERE o1."result" = 'Resistant' AND o1."drug_id"!=o2."drug_id" AND 
julianday(o2."date_administered") - julianday(o1."date_administered") BETWEEN 0 AND 30;

-- Query 2: Success rate per drug
SELECT "drugs"."name" AS 'drug_name',
COUNT(*) AS 'times_given',
SUM(CASE WHEN "outcomes"."result"='Susceptible' THEN 1 ELSE 0 END) AS 'times_successful',
ROUND(100.0* SUM(CASE WHEN "outcomes"."result"='Susceptible' THEN 1 ELSE 0 END)/COUNT(*),1) AS 'success_rate'
FROM "outcomes"
JOIN "drugs" ON "drugs"."drug_id" = "outcomes"."drug_id"
GROUP BY "drugs"."drug_id"
ORDER BY "success_rate" DESC;

-- Query 3: Adverse events per drug
-- this one uses LEFT JOIN on purpose instead of a plain JOIN. A plain JOIN only keeps
-- rows where a match exists on BOTH sides — so any drug with zero
-- adverse events would just silently vanish from the results instead
-- of showing up as 0. LEFT JOIN keeps every row from "drugs" (the left
-- table) no matter what, and fills in NULLs where there's no match.
SELECT "drugs"."name" AS 'drug_name',
COUNT("adverse_events"."adverse_event_id") AS 'adverse_event_count'
FROM "drugs"
LEFT JOIN "adverse_events" ON "adverse_events"."drug_id" = "drugs"."drug_id"
GROUP BY "drugs"."drug_id"
ORDER BY "adverse_event_count" DESC;

-- View: high_risk_patients
-- Anywhere in the project from here on, "SELECT * FROM
-- high_risk_patients" replaces retyping this whole block.
CREATE VIEW "high_risk_patients" AS 
SELECT "patients"."patient_id","patients"."name",COUNT(*) AS 'resistant_count'
FROM "patients"
JOIN "outcomes" ON "outcomes"."patient_id" = "patients"."patient_id"
WHERE "outcomes"."result" = 'Resistant'
GROUP BY "patients"."patient_id"
HAVING COUNT(*)>=2;