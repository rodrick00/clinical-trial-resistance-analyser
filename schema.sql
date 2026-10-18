-- Design: patients/drugs have no FK dependencies and are created first.
-- outcomes/adverse_events each reference both, so they're created last.

PRAGMA foreign_keys = ON;
CREATE TABLE "patients" (
    "patient_id" INTEGER,
    "name" TEXT NOT NULL,
    "age" INTEGER NOT NULL CHECK("age">0),
    "condition" TEXT NOT NULL,
    PRIMARY KEY ("patient_id")
);
CREATE TABLE "drugs" (
    "drug_id" INTEGER,
    "name" TEXT NOT NULL,
    "class" TEXT NOT NULL,
    "target_bacteria" TEXT NOT NULL,
    PRIMARY KEY ("drug_id")
);

CREATE TABLE "outcomes" (
    "outcome_id" INTEGER,
    "patient_id" INTEGER NOT NULL,
    "drug_id" INTEGER NOT NULL,
    "date_administered" TEXT NOT NULL,
    "zone_mm" NUMERIC CHECK ("zone_mm">=0),
    "mic_value" NUMERIC CHECK ("mic_value">=0),
    "result" TEXT NOT NULL CHECK ("result" IN ('Resistant','Intermediate','Susceptible')),
    PRIMARY KEY ("outcome_id"),
    FOREIGN KEY ("patient_id") REFERENCES "patients"("patient_id"),
    FOREIGN KEY ("drug_id") REFERENCES "drugs"("drug_id")
);
CREATE TABLE "adverse_events" (
    "adverse_event_id" INTEGER,
    "patient_id" INTEGER NOT NULL,
    "drug_id" INTEGER NOT NULL,
    "event_type" TEXT NOT NULL,
    "date_occurred" TEXT NOT NULL,
    PRIMARY KEY ("adverse_event_id"),
    FOREIGN KEY ("patient_id") REFERENCES "patients"("patient_id"),
    FOREIGN KEY ("drug_id") REFERENCES "drugs"("drug_id")
);

INSERT INTO "patients" ("patient_id", "name", "age", "condition")
VALUES 
(1,'Elena Gilbert',34,'Urinary Tract Infection'),
(2,'Rahul Nair',58,'Pneumonia'),
(3,'Priyanka Dayalani',27,'Sepsis'),
(4,'Shweta Rajput',45,'Skin and Soft Tissue Infection'),
(5,'Parveen Mujawar',62,'Bloodstream Infection'),
(6,'Sarah Munshi',19,'Bronchitis'),
(7,'Khushbu Nanware',71,'Osteomyelitis'),
(8,'Rutuja Kulkarni',38,'Meningitis'),
(9,'Priya Patel',50,'Endocarditis'),
(10,'Taabish Shaikh',29,'Wound Infection');

INSERT INTO "drugs" ("drug_id", "name", "class", "target_bacteria")
VALUES
(1,'Amoxicillin','Penicillin','Streptococcus pneumoniae'),
(2,'Ciprofloxacin','Fluoroquinolone','Escherichia coli'),
(3,'Azithromycin','Macrolide','Mycoplasma pneumoniae'),
(4,'Ceftriaxone','Cephalosporin','Neisseria meningitidis'),
(5,'Gentamicin','Aminoglycoside','Pseudomonas aeruginosa');

INSERT INTO "outcomes" ("outcome_id", "patient_id", "drug_id", "date_administered", "zone_mm", "mic_value", "result")
VALUES 
(1,1,2,'2026-01-05',10,32,'Resistant'),
(2,1,4,'2026-01-18',22,2,'Susceptible'),
(3,1,1,'2026-03-01',21,2,'Susceptible'),
(4,2,3,'2026-01-08',19,2,'Susceptible'),
(5,2,4,'2026-02-14',23,1,'Susceptible'),
(6,2,5,'2026-03-10',9,36,'Resistant'),
(7,3,1,'2026-01-05',8,64,'Resistant'),
(8,3,2,'2026-02-15',15,14,'Intermediate'),
(9,3,4,'2026-03-20',20,2,'Susceptible'),
(10,4,2,'2026-01-12',10,32,'Resistant'),
(11,4,1,'2026-01-15',20,2,'Susceptible'),
(12,4,4,'2026-02-20',24,1,'Susceptible'),
(13,5,1,'2026-02-01',9,48,'Resistant'),
(14,5,5,'2026-02-20',24,1,'Susceptible'),
(15,5,3,'2026-03-05',22,2,'Susceptible'),
(16,6,5,'2026-01-20',16,12,'Intermediate'),
(17,6,3,'2026-01-22',18,4,'Susceptible'),
(18,6,1,'2026-02-01',10,32,'Resistant'),
(19,7,4,'2026-01-05',9,40,'Resistant'),
(20,7,5,'2026-01-06',22,2,'Susceptible'),
(21,7,2,'2026-02-10',20,2,'Susceptible'),
(22,8,2,'2026-01-10',11,24,'Resistant'),
(23,8,3,'2026-01-25',16,10,'Intermediate'),
(24,8,1,'2026-02-05',19,3,'Susceptible'),
(25,9,3,'2026-01-15',12,20,'Resistant'),
(26,9,5,'2026-02-18',16,11,'Intermediate'),
(27,9,2,'2026-04-01',21,1.5,'Susceptible'),
(28,10,1,'2026-01-25',11,28,'Resistant'),
(29,10,2,'2026-02-02',20,2,'Susceptible'),
(30,10,3,'2026-03-01',21,1.5,'Susceptible'),
(31, 5,  2, '2026-03-15', 9,  40,  'Resistant'),
(32, 8,  4, '2026-02-20', 8,  50,  'Resistant');

INSERT INTO "adverse_events" ("adverse_event_id", "patient_id", "drug_id", "event_type", "date_occurred")
VALUES
(1,1,2,'Nausea','2026-01-06'),
(2,2,4,'Diarrhea','2026-02-16'),
(3,3,1,'Skin rash','2026-01-07'),
(4,4,2,'Tendon pain','2026-01-14'),
(5,5,5,'Ototoxicity','2026-02-22'),
(6,7,4,'Allergic reaction','2026-01-07'),
(7,8,3,'GI upset','2026-01-26'),
(8,9,2,'Photosensitivity','2026-04-03');

-- Expansion (Oct 14): 12 more patients (IDs 11-22)
INSERT INTO "patients" ("patient_id","name","age", "condition")
VALUES
(11,'Tarak Mehta',52,'Pneumonia'),
(12,'Neha Bora',31,'Urinary Tract Infection'),
(13,'Imran Khan',64,'Bloodstream Infection'),
(14,'Anaya Desai',18,'Skin and Soft Tissue Infection'),
(15,'Vikram Rao',40,'Sepsis'),
(16,'Meena Iyer',39,'Urinary Tract Infection'),
(17,'Sanjay Patel',75,'Endocarditis'),
(18,'Fatima Shaikh',23,'Wound Infection'),
(19,'Rohan Joshi',44,'Osteomyelitis'),
(20,'Divya Nair',35,'Bronchitis'),
(21,'Hardeep Singh',59,'Pneumonia'),
(22,'Isha Verma',28,'Bloodstream Infection');

-- Expansion (Oct 14): 3 more drugs (IDs 6-8) so all 5 target bacteria are covered
INSERT INTO "drugs" ("drug_id", "name", "class", "target_bacteria")
VALUES
(6,'Vancomycin','Glycopeptide','Staphylococcus aureus'),
(7,'Meropenem','Carbapenem','Klebsiella pneumoniae'),
(8,'Linezolid','Oxazolidinone','Enterococcus faecium');

-- Expansion (Oct 14): 34 more outcomes (IDs 33-66)
INSERT INTO "outcomes" ("outcome_id", "patient_id", "drug_id", "date_administered", "zone_mm", "mic_value", "result")
VALUES
(33,11,3,'2026-04-05',11,22,'Resistant'),
(34,11,7,'2026-04-15',23,1,'Susceptible'),
(35,12,2,'2026-04-08',9,40,'Resistant'),
(36,12,7,'2026-04-12',21,2,'Susceptible'),
(37,13,6,'2026-04-10',NULL,16,'Resistant'),
(38,13,8,'2026-04-22',24,1,'Susceptible'),
(39,13,5,'2026-05-02',10,34,'Resistant'),
(40,14,6,'2026-04-18',NULL,1,'Susceptible'),
(41,14,1,'2026-05-01',20,2,'Susceptible'),
(42,15,4,'2026-04-20',8,52,'Resistant'),
(43,15,7,'2026-04-24',22,1,'Susceptible'),
(44,15,2,'2026-05-15',14,12,'Intermediate'),
(45,16,2,'2026-04-22',10,30,'Resistant'),
(46,16,8,'2026-07-05',24,1,'Susceptible'),
(47,17,6,'2026-05-03',NULL,2,'Susceptible'),
(48,17,8,'2026-05-10',25,1,'Susceptible'),
(49,17,5,'2026-05-20',16,11,'Intermediate'),
(50,18,6,'2026-05-08',NULL,8,'Intermediate'),
(51,18,1,'2026-05-12',9,50,'Resistant'),
(52,18,4,'2026-05-20',23,1,'Susceptible'),
(53,19,6,'2026-05-15',NULL,1,'Susceptible'),
(54,19,2,'2026-05-25',10,34,'Resistant'),
(55,19,7,'2026-05-30',22,2,'Susceptible'),
(56,20,3,'2026-05-18',22,2,'Susceptible'),
(57,20,1,'2026-05-28',19,3,'Susceptible'),
(58,21,7,'2026-06-02',24,1,'Susceptible'),
(59,21,3,'2026-06-05',12,20,'Resistant'),
(60,21,8,'2026-06-12',23,2,'Susceptible'),
(61,22,8,'2026-06-15',17,16,'Resistant'),
(62,22,6,'2026-06-20',NULL,16,'Resistant'),
(63,22,7,'2026-06-28',23,1,'Susceptible'),
(64,9,6,'2026-04-15',NULL,2,'Susceptible'),
(65,7,8,'2026-03-12',21,4,'Intermediate'),
(66,2,7,'2026-04-02',23,1,'Susceptible');

-- Expansion (Oct 14): 10 more adverse events (IDs 9-18). Meropenem has none on purpose
INSERT INTO "adverse_events" ("adverse_event_id", "patient_id", "drug_id", "event_type", "date_occurred")
VALUES
(9,12,2,'Tendon pain','2026-04-10'),
(10,13,6,'Nephrotoxicity','2026-04-14'),
(11,13,5,'Ototoxicity','2026-05-06'),
(12,17,6,'Infusion reaction','2026-05-04'),
(13,17,8,'Thrombocytopenia','2026-05-14'),
(14,21,8,'Nausea','2026-06-13'),
(15,19,2,'Photosensitivity','2026-05-27'),
(16,14,1,'Skin rash','2026-05-03'),
(17,15,4,'Diarrhea','2026-04-22'),
(18,21,3,'GI upset','2026-06-06');


CREATE VIEW "high_risk_patients" AS 
SELECT "patients"."patient_id","patients"."name",COUNT("outcomes"."outcome_id") AS 'resistant_count'
FROM "patients"
JOIN "outcomes" ON "outcomes"."patient_id" = "patients"."patient_id" 
WHERE "outcomes"."result" = 'Resistant'
GROUP BY "patients"."patient_id"
HAVING "resistant_count" >= 2;