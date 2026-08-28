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

