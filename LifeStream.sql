DROP DATABASE IF EXISTS lifestream;
CREATE DATABASE lifestream;
USE lifestream;

CREATE TABLE DONOR (
    Donor_ID INT NOT NULL,
    Full_Name VARCHAR(100) NOT NULL,
    Age INT NOT NULL,
    Gender VARCHAR(10),
    Street VARCHAR(100),
    City VARCHAR(50),
    State VARCHAR(50),
    Pincode VARCHAR(15),
    Blood_Group VARCHAR(5) NOT NULL,
    Consent_Status VARCHAR(20) NOT NULL DEFAULT 'Signed',
    CONSTRAINT pk_donor PRIMARY KEY (Donor_ID),
    CONSTRAINT ck_donor_age CHECK (Age >= 18),
    CONSTRAINT ck_donor_gender CHECK (Gender IN ('Male', 'Female', 'Other')),
    CONSTRAINT ck_donor_consent CHECK (Consent_Status IN ('Signed', 'Revoked'))
);

CREATE TABLE DONOR_CONTACT (
    Donor_ID INT NOT NULL,
    Contact_No VARCHAR(20) NOT NULL,
    CONSTRAINT pk_donor_contact PRIMARY KEY (Donor_ID, Contact_No),
    CONSTRAINT fk_donor_contact_donor FOREIGN KEY (Donor_ID)
        REFERENCES DONOR (Donor_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE RECIPIENT (
    Recipient_ID INT NOT NULL,
    Full_Name VARCHAR(100) NOT NULL,
    Age INT NOT NULL,
    Gender VARCHAR(10),
    Blood_Group VARCHAR(5) NOT NULL,
    Urgency_Level INT NOT NULL,
    Registration_Date DATE NOT NULL,
    CONSTRAINT pk_recipient PRIMARY KEY (Recipient_ID),
    CONSTRAINT ck_recipient_age CHECK (Age >= 0),
    CONSTRAINT ck_recipient_urgency CHECK (Urgency_Level BETWEEN 1 AND 5),
    CONSTRAINT ck_recipient_gender CHECK (Gender IN ('Male', 'Female', 'Other'))
);

CREATE TABLE RECIPIENT_HLA (
    Recipient_ID INT NOT NULL,
    HLA_Type VARCHAR(20) NOT NULL,
    CONSTRAINT pk_recipient_hla PRIMARY KEY (Recipient_ID, HLA_Type),
    CONSTRAINT fk_recipient_hla_recipient FOREIGN KEY (Recipient_ID)
        REFERENCES RECIPIENT (Recipient_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE HOSPITAL (
    Hospital_ID INT NOT NULL,
    Hospital_Name VARCHAR(100) NOT NULL,
    License_Number VARCHAR(50) NOT NULL,
    Facility_Type VARCHAR(50),
    City VARCHAR(50),
    Zone VARCHAR(50),
    Pincode VARCHAR(15),
    Emergency_Contact VARCHAR(20) NOT NULL,
    CONSTRAINT pk_hospital PRIMARY KEY (Hospital_ID),
    CONSTRAINT uq_hospital_license UNIQUE (License_Number),
    CONSTRAINT ck_hospital_type CHECK (Facility_Type IN ('Government', 'Private', 'Trust'))
);

CREATE TABLE BLOOD_BANK (
    Bank_ID INT NOT NULL,
    Bank_Name VARCHAR(100) NOT NULL,
    License_No VARCHAR(50) NOT NULL,
    Storage_Capacity_Units INT,
    Contact_Person VARCHAR(100),
    City VARCHAR(50),
    Pincode VARCHAR(15),
    CONSTRAINT pk_blood_bank PRIMARY KEY (Bank_ID),
    CONSTRAINT uq_blood_bank_license UNIQUE (License_No),
    CONSTRAINT ck_bank_capacity CHECK (Storage_Capacity_Units > 0)
);

CREATE TABLE BLOOD_BAG (
    Bag_ID INT NOT NULL,
    Bank_ID INT NOT NULL,
    Donor_ID INT NOT NULL,
    Blood_Group VARCHAR(5) NOT NULL,
    Component_Type VARCHAR(30) NOT NULL,
    Volume_ML INT NOT NULL,
    Collection_Date DATE NOT NULL,
    Expiry_Date DATE NOT NULL,
    Bag_Status VARCHAR(20) NOT NULL DEFAULT 'Available',
    CONSTRAINT pk_blood_bag PRIMARY KEY (Bag_ID),
    CONSTRAINT fk_bag_bank FOREIGN KEY (Bank_ID)
        REFERENCES BLOOD_BANK (Bank_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_bag_donor FOREIGN KEY (Donor_ID)
        REFERENCES DONOR (Donor_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_bag_volume CHECK (Volume_ML > 0),
    CONSTRAINT ck_bag_dates CHECK (Expiry_Date >= Collection_Date),
    CONSTRAINT ck_bag_component CHECK (Component_Type IN ('Whole Blood', 'RBC', 'Platelets', 'Plasma')),
    CONSTRAINT ck_bag_status CHECK (Bag_Status IN ('Available', 'Reserved', 'Transfused', 'Expired'))
);

CREATE TABLE TRANSPLANT_COORDINATOR (
    Coordinator_ID INT NOT NULL,
    Hospital_ID INT NOT NULL,
    Coordinator_Name VARCHAR(100) NOT NULL,
    Certification_No VARCHAR(50) NOT NULL,
    Phone_Number VARCHAR(20),
    Experience_Years INT,
    CONSTRAINT pk_coordinator PRIMARY KEY (Coordinator_ID),
    CONSTRAINT uq_coordinator_cert UNIQUE (Certification_No),
    CONSTRAINT fk_coordinator_hospital FOREIGN KEY (Hospital_ID)
        REFERENCES HOSPITAL (Hospital_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_coordinator_exp CHECK (Experience_Years >= 0)
);

CREATE TABLE ORGAN_RECORD (
    Organ_ID INT NOT NULL,
    Coordinator_ID INT NOT NULL,
    Recipient_ID INT NULL,
    Organ_Type VARCHAR(30) NOT NULL,
    Donor_Blood_Group VARCHAR(5) NOT NULL,
    Preservation_Start_Time TIMESTAMP NOT NULL,
    Max_Viable_Hours INT NOT NULL,
    Cold_Ischemia_Status VARCHAR(30) NOT NULL DEFAULT 'Optimal',
    CONSTRAINT pk_organ_record PRIMARY KEY (Organ_ID),
    CONSTRAINT fk_organ_coordinator FOREIGN KEY (Coordinator_ID)
        REFERENCES TRANSPLANT_COORDINATOR (Coordinator_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_organ_recipient FOREIGN KEY (Recipient_ID)
        REFERENCES RECIPIENT (Recipient_ID)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT ck_organ_viable CHECK (Max_Viable_Hours > 0),
    CONSTRAINT ck_organ_type CHECK (Organ_Type IN ('Heart', 'Liver', 'Kidney', 'Lung', 'Pancreas')),
    CONSTRAINT ck_organ_status CHECK (Cold_Ischemia_Status IN ('Optimal', 'Critical', 'Expired'))
);

CREATE TABLE MATCH_REQUEST (
    Request_ID INT NOT NULL,
    Hospital_ID INT NOT NULL,
    Recipient_ID INT NOT NULL,
    Request_Timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Required_Resource_Type VARCHAR(20) NOT NULL,
    Required_Blood_Group VARCHAR(5) NOT NULL,
    Priority_Score INT DEFAULT 0,
    Request_Status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    CONSTRAINT pk_match_request PRIMARY KEY (Request_ID),
    CONSTRAINT fk_request_hospital FOREIGN KEY (Hospital_ID)
        REFERENCES HOSPITAL (Hospital_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_request_recipient FOREIGN KEY (Recipient_ID)
        REFERENCES RECIPIENT (Recipient_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_request_resource CHECK (Required_Resource_Type IN ('Blood', 'Organ')),
    CONSTRAINT ck_request_status CHECK (Request_Status IN ('Pending', 'Matching', 'Fulfilled', 'Cancelled'))
);

CREATE TABLE TRANSIT_LOG (
    Request_ID INT NOT NULL,
    Log_Sequence_ID INT NOT NULL,
    Departure_Timestamp TIMESTAMP NOT NULL,
    Expected_Arrival TIMESTAMP NULL,
    Current_GPS VARCHAR(100) NULL,
    Cold_Box_Temp DECIMAL(4,2) NULL,
    Transit_Status VARCHAR(20) NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT pk_transit_log PRIMARY KEY (Request_ID, Log_Sequence_ID),
    CONSTRAINT fk_transit_request FOREIGN KEY (Request_ID)
        REFERENCES MATCH_REQUEST (Request_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT ck_transit_status CHECK (Transit_Status IN ('Scheduled', 'In-Transit', 'Delivered', 'Delayed'))
);

CREATE TABLE ALLOCATION_MATCH (
    Match_ID INT NOT NULL,
    Request_ID INT NOT NULL,
    Organ_ID INT NULL,
    Bag_ID INT NULL,
    Match_Timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Compatibility_Score_Percentage DECIMAL(5,2) NULL,
    Medical_Approval_Status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    Override_Notes TEXT NULL,
    CONSTRAINT pk_allocation_match PRIMARY KEY (Match_ID),
    CONSTRAINT fk_match_request FOREIGN KEY (Request_ID)
        REFERENCES MATCH_REQUEST (Request_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_match_organ FOREIGN KEY (Organ_ID)
        REFERENCES ORGAN_RECORD (Organ_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_match_bag FOREIGN KEY (Bag_ID)
        REFERENCES BLOOD_BAG (Bag_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT ck_match_score CHECK (Compatibility_Score_Percentage BETWEEN 0 AND 100),
    CONSTRAINT ck_match_approval CHECK (Medical_Approval_Status IN ('Pending', 'Approved', 'Rejected'))
);

INSERT INTO DONOR (Donor_ID, Full_Name, Age, Gender, Street, City, State, Pincode, Blood_Group, Consent_Status) VALUES
(101, 'Aarav Sharma', 28, 'Male', '42 Sector 17 Market Road', 'Chandigarh', 'Chandigarh', '160017', 'O-', 'Signed'),
(102, 'Simran Kaur', 34, 'Female', '118 Model Town Phase 2', 'Ludhiana', 'Punjab', '141002', 'A+', 'Signed'),
(103, 'Rohan Verma', 25, 'Male', '75 Rajpur Road', 'Dehradun', 'Uttarakhand', '248001', 'B+', 'Signed');

INSERT INTO DONOR_CONTACT (Donor_ID, Contact_No) VALUES
(101, '+91-9876543210'),
(101, '+91-9876500112'),
(102, '+91-9811122233'),
(103, '+91-9822233344');

INSERT INTO RECIPIENT (Recipient_ID, Full_Name, Age, Gender, Blood_Group, Urgency_Level, Registration_Date) VALUES
(201, 'Meera Nair', 45, 'Female', 'O-', 5, '2026-09-12'),
(202, 'Kabir Malhotra', 52, 'Male', 'A+', 4, '2026-10-01'),
(203, 'Ananya Gupta', 19, 'Female', 'B+', 3, '2026-10-18');

INSERT INTO RECIPIENT_HLA (Recipient_ID, HLA_Type) VALUES
(201, 'HLA-A2'),
(201, 'HLA-B27'),
(202, 'HLA-DR4'),
(203, 'HLA-A1');

INSERT INTO HOSPITAL (Hospital_ID, Hospital_Name, License_Number, Facility_Type, City, Zone, Pincode, Emergency_Contact) VALUES
(301, 'PGIMER Trauma & Transplant Center', 'HOSP-CH-001', 'Government', 'Chandigarh', 'North-1', '160012', '0172-2747585'),
(302, 'Dayanand Medical College & Hospital', 'HOSP-PB-002', 'Trust', 'Ludhiana', 'North-2', '141001', '0161-4687700'),
(303, 'Max Super Speciality Hospital', 'HOSP-DL-003', 'Private', 'New Delhi', 'Central-1', '110017', '011-26515050');

INSERT INTO BLOOD_BANK (Bank_ID, Bank_Name, License_No, Storage_Capacity_Units, Contact_Person, City, Pincode) VALUES
(401, 'Rotary Blood Bank Chandigarh', 'BB-CH-101', 600, 'Dr. Neha Kapoor', 'Chandigarh', '160036'),
(402, 'Red Cross Regional Blood Center', 'BB-PB-102', 850, 'Dr. Harpreet Gill', 'Ludhiana', '141001'),
(403, 'National Lifesaver Blood Hub', 'BB-DL-103', 1000, 'Dr. Vikram Sethi', 'New Delhi', '110029');

INSERT INTO BLOOD_BAG (Bag_ID, Bank_ID, Donor_ID, Blood_Group, Component_Type, Volume_ML, Collection_Date, Expiry_Date, Bag_Status) VALUES
(501, 401, 101, 'O-', 'RBC', 350, '2026-10-20', '2026-12-01', 'Reserved'),
(502, 402, 102, 'A+', 'Platelets', 250, '2026-11-10', '2026-11-15', 'Reserved'),
(503, 401, 103, 'B+', 'Whole Blood', 450, '2026-11-05', '2026-12-10', 'Available');

INSERT INTO TRANSPLANT_COORDINATOR (Coordinator_ID, Hospital_ID, Coordinator_Name, Certification_No, Phone_Number, Experience_Years) VALUES
(601, 301, 'Dr. Kavita Rao', 'NOTTO-COORD-01', '+91-9915011223', 9),
(602, 302, 'Dr. Manish Bansal', 'NOTTO-COORD-02', '+91-9814099887', 6),
(603, 303, 'Dr. Priya Menon', 'NOTTO-COORD-03', '+91-9810055443', 12);

INSERT INTO ORGAN_RECORD (Organ_ID, Coordinator_ID, Recipient_ID, Organ_Type, Donor_Blood_Group, Preservation_Start_Time, Max_Viable_Hours, Cold_Ischemia_Status) VALUES
(701, 601, 201, 'Kidney', 'O-', '2026-11-13 06:30:00', 24, 'Optimal'),
(702, 602, NULL, 'Liver', 'A+', '2026-11-13 08:00:00', 12, 'Optimal'),
(703, 603, 203, 'Heart', 'B+', '2026-11-13 07:15:00', 4, 'Critical');

INSERT INTO MATCH_REQUEST (Request_ID, Hospital_ID, Recipient_ID, Request_Timestamp, Required_Resource_Type, Required_Blood_Group, Priority_Score, Request_Status) VALUES
(801, 301, 201, '2026-11-13 06:45:00', 'Organ', 'O-', 98, 'Fulfilled'),
(802, 302, 202, '2026-11-13 09:10:00', 'Blood', 'A+', 85, 'Matching'),
(803, 303, 203, '2026-11-13 10:00:00', 'Blood', 'B+', 72, 'Pending');

INSERT INTO TRANSIT_LOG (Request_ID, Log_Sequence_ID, Departure_Timestamp, Expected_Arrival, Current_GPS, Cold_Box_Temp, Transit_Status) VALUES
(801, 1, '2026-11-13 07:00:00', '2026-11-13 07:45:00', '30.7642 N, 76.7745 E', 4.10, 'Delivered'),
(802, 1, '2026-11-13 09:30:00', '2026-11-13 10:15:00', '30.9010 N, 75.8573 E', 22.00, 'In-Transit'),
(802, 2, '2026-11-13 09:30:00', '2026-11-13 10:15:00', '30.9125 N, 75.8490 E', 21.80, 'In-Transit');

INSERT INTO ALLOCATION_MATCH (Match_ID, Request_ID, Organ_ID, Bag_ID, Match_Timestamp, Compatibility_Score_Percentage, Medical_Approval_Status, Override_Notes) VALUES
(901, 801, 701, NULL, '2026-11-13 06:50:00', 96.50, 'Approved', 'Universal O- donor matched with high urgency recipient'),
(902, 802, NULL, 502, '2026-11-13 09:20:00', 99.00, 'Approved', NULL),
(903, 803, NULL, 503, '2026-11-13 10:05:00', 94.25, 'Pending', 'Awaiting crossmatch confirmation');

SHOW TABLES;
DESCRIBE BLOOD_BAG;
DESCRIBE ALLOCATION_MATCH;

DROP PROCEDURE IF EXISTS Allocate_Blood_Bag;
DELIMITER $$
CREATE PROCEDURE Allocate_Blood_Bag(
    IN mid INT,
    IN req_id INT,
    IN bid INT,
    IN comp_score DECIMAL(5,2),
    IN notes TEXT
)
BEGIN
    DECLARE b_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR NOT FOUND
    BEGIN
        SELECT 'Error: Blood bag does not exist' AS Message;
    END;

    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        SELECT 'Error: Invalid Request ID' AS Message;
    END;

    SELECT Bag_Status INTO b_status
    FROM BLOOD_BAG
    WHERE Bag_ID = bid;

    IF b_status <> 'Available' THEN
        SELECT 'Error: Blood bag is not available' AS Message;
    ELSE
        INSERT INTO ALLOCATION_MATCH (
            Match_ID, Request_ID, Organ_ID, Bag_ID,
            Compatibility_Score_Percentage, Medical_Approval_Status, Override_Notes
        ) VALUES (
            mid, req_id, NULL, bid,
            comp_score, 'Pending', notes
        );
        SELECT 'Blood bag allocated successfully' AS Message;
    END IF;
END $$
DELIMITER ;

CALL Allocate_Blood_Bag(904, 803, 503, 95.50, 'Crossmatch verified for B+ transfusion');
CALL Allocate_Blood_Bag(905, 803, 999, 95.50, 'Test invalid bag');
CALL Allocate_Blood_Bag(905, 999, 503, 95.50, 'Test invalid request');

DROP PROCEDURE IF EXISTS Add_Blood_Bag;
DELIMITER $$
CREATE PROCEDURE Add_Blood_Bag(
    IN bid INT,
    IN bnk_id INT,
    IN dnr_id INT,
    IN bgroup VARCHAR(5),
    IN ctype VARCHAR(30),
    IN vol INT,
    IN cdate DATE,
    IN edate DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        SELECT 'Error: Bank ID or Donor ID does not exist' AS Message;
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error: Invalid blood bag record' AS Message;
    END;

    IF vol IS NULL OR vol <= 0 OR edate < cdate THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid blood bag volume or expiry date';
    END IF;

    INSERT INTO BLOOD_BAG (
        Bag_ID, Bank_ID, Donor_ID, Blood_Group,
        Component_Type, Volume_ML, Collection_Date, Expiry_Date, Bag_Status
    ) VALUES (
        bid, bnk_id, dnr_id, bgroup,
        ctype, vol, cdate, edate, 'Available'
    );

    SELECT 'Blood bag record added successfully' AS Message;
END $$
DELIMITER ;

CALL Add_Blood_Bag(504, 401, 101, 'O-', 'Plasma', 300, '2026-12-01', '2027-03-01');
CALL Add_Blood_Bag(505, 401, 101, 'O-', 'Plasma', -250, '2026-12-01', '2027-03-01');

DROP PROCEDURE IF EXISTS Display_Organs;
DELIMITER $$
CREATE PROCEDURE Display_Organs()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE oid INT;
    DECLARE otype VARCHAR(30);
    DECLARE bgroup VARCHAR(5);
    DECLARE istatus VARCHAR(30);

    DECLARE organ_cursor CURSOR FOR
        SELECT Organ_ID, Organ_Type, Donor_Blood_Group, Cold_Ischemia_Status
        FROM ORGAN_RECORD
        ORDER BY Organ_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET done = 1;

    DROP TEMPORARY TABLE IF EXISTS Organ_Result;
    CREATE TEMPORARY TABLE Organ_Result (
        Organ_ID INT,
        Organ_Type VARCHAR(30),
        Donor_Blood_Group VARCHAR(5),
        Cold_Ischemia_Status VARCHAR(30)
    );

    OPEN organ_cursor;
    organ_loop: LOOP
        FETCH organ_cursor INTO oid, otype, bgroup, istatus;
        IF done = 1 THEN
            LEAVE organ_loop;
        END IF;
        INSERT INTO Organ_Result VALUES (oid, otype, bgroup, istatus);
    END LOOP;
    CLOSE organ_cursor;

    SELECT * FROM Organ_Result;
    DROP TEMPORARY TABLE Organ_Result;
END $$
DELIMITER ;

CALL Display_Organs();

DROP PROCEDURE IF EXISTS Calculate_Total_Blood_Volume;
DELIMITER $$
CREATE PROCEDURE Calculate_Total_Blood_Volume()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE vol INT;
    DECLARE total INT DEFAULT 0;

    DECLARE bag_cursor CURSOR FOR
        SELECT Volume_ML
        FROM BLOOD_BAG
        WHERE Bag_Status = 'Available';

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET done = 1;

    OPEN bag_cursor;
    vol_loop: LOOP
        FETCH bag_cursor INTO vol;
        IF done = 1 THEN
            LEAVE vol_loop;
        END IF;
        SET total = total + vol;
    END LOOP;
    CLOSE bag_cursor;

    SELECT total AS Total_Available_Volume_ML;
END $$
DELIMITER ;

CALL Calculate_Total_Blood_Volume();

DROP FUNCTION IF EXISTS Total_Hospital_Requests;
DELIMITER $$
CREATE FUNCTION Total_Hospital_Requests(hid INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE total INT;
    SELECT COUNT(*) INTO total
    FROM MATCH_REQUEST
    WHERE Hospital_ID = hid;
    RETURN total;
END $$
DELIMITER ;

SELECT Total_Hospital_Requests(301) AS Total_Requests;
SELECT Hospital_ID, Hospital_Name, Total_Hospital_Requests(Hospital_ID) AS Total_Requests
FROM HOSPITAL;

DROP FUNCTION IF EXISTS Average_Compatibility_Score;
DELIMITER $$
CREATE FUNCTION Average_Compatibility_Score(req_id INT)
RETURNS DECIMAL(5,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE avg_score DECIMAL(5,2);
    SELECT AVG(Compatibility_Score_Percentage) INTO avg_score
    FROM ALLOCATION_MATCH
    WHERE Request_ID = req_id;
    RETURN avg_score;
END $$
DELIMITER ;

SELECT Average_Compatibility_Score(803) AS Avg_Compatibility_Score;
SELECT Request_ID, Required_Resource_Type, Average_Compatibility_Score(Request_ID) AS Avg_Compatibility_Score
FROM MATCH_REQUEST;

DROP TRIGGER IF EXISTS Check_Compatibility_Score;
DELIMITER $$
CREATE TRIGGER Check_Compatibility_Score
BEFORE INSERT ON ALLOCATION_MATCH
FOR EACH ROW
BEGIN
    IF NOT (
        (NEW.Organ_ID IS NOT NULL AND NEW.Bag_ID IS NULL) OR
        (NEW.Organ_ID IS NULL AND NEW.Bag_ID IS NOT NULL)
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Exactly one of Organ_ID or Bag_ID must be provided';
    END IF;

    IF NEW.Compatibility_Score_Percentage IS NULL
       OR NEW.Compatibility_Score_Percentage < 0
       OR NEW.Compatibility_Score_Percentage > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Compatibility score must be between 0 and 100';
    END IF;
END $$
DELIMITER ;

DROP TRIGGER IF EXISTS Update_Bag_Status;
DELIMITER $$
CREATE TRIGGER Update_Bag_Status
AFTER UPDATE ON ALLOCATION_MATCH
FOR EACH ROW
BEGIN
    IF OLD.Medical_Approval_Status <> 'Approved'
       AND NEW.Medical_Approval_Status = 'Approved'
       AND NEW.Bag_ID IS NOT NULL THEN
        UPDATE BLOOD_BAG
        SET Bag_Status = 'Reserved'
        WHERE Bag_ID = NEW.Bag_ID
          AND Bag_Status = 'Available';
    END IF;
END $$
DELIMITER ;

-- Trigger test cases
INSERT INTO ALLOCATION_MATCH (
    Match_ID, Request_ID, Organ_ID, Bag_ID,
    Compatibility_Score_Percentage, Medical_Approval_Status, Override_Notes
) VALUES (
    906, 803, NULL, 504, 115.00, 'Pending', 'Invalid score test'
);

INSERT INTO ALLOCATION_MATCH (
    Match_ID, Request_ID, Organ_ID, Bag_ID,
    Compatibility_Score_Percentage, Medical_Approval_Status, Override_Notes
) VALUES (
    906, 803, NULL, 504, NULL, 'Pending', 'Null score test'
);

INSERT INTO ALLOCATION_MATCH (
    Match_ID, Request_ID, Organ_ID, Bag_ID,
    Compatibility_Score_Percentage, Medical_Approval_Status, Override_Notes
) VALUES (
    906, 803, NULL, 504, 97.50, 'Pending', 'Validated crossmatch'
);

SELECT * FROM ALLOCATION_MATCH;

UPDATE ALLOCATION_MATCH
SET Medical_Approval_Status = 'Approved'
WHERE Match_ID = 903;

SELECT * FROM BLOOD_BAG WHERE Bag_ID = 503;

UPDATE ALLOCATION_MATCH
SET Medical_Approval_Status = 'Approved'
WHERE Match_ID = 906;

SELECT * FROM BLOOD_BAG WHERE Bag_ID = 504;

SHOW PROCEDURE STATUS WHERE Db = 'lifestream';
SHOW FUNCTION STATUS WHERE Db = 'lifestream';
SHOW TRIGGERS FROM lifestream;