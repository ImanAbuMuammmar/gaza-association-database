-- Oracle SQL schema for an aid distribution database.
-- This file contains table definitions only; it has no personal records or passwords.

CREATE TABLE Aid_Types (
    aid_type_id NUMBER(12) CONSTRAINT pk_aid_types PRIMARY KEY,
    aid_name VARCHAR2(100) NOT NULL,
    aid_category VARCHAR2(100) NOT NULL,
    description VARCHAR2(500)
);

CREATE TABLE Inventory (
    item_id NUMBER(12) CONSTRAINT pk_inventory PRIMARY KEY,
    item_name VARCHAR2(100) NOT NULL,
    quantity NUMBER(12) NOT NULL,
    expiry_date DATE,
    aid_type_id NUMBER(12),
    CONSTRAINT ck_inventory_qty CHECK (quantity >= 0),
    CONSTRAINT fk_inventory_type FOREIGN KEY (aid_type_id) REFERENCES Aid_Types(aid_type_id)
);

CREATE TABLE Employees (
    employee_id NUMBER(12) CONSTRAINT pk_employees PRIMARY KEY,
    employee_name VARCHAR2(100) NOT NULL,
    role VARCHAR2(50),
    phone VARCHAR2(20) NOT NULL,
    hire_date DATE DEFAULT SYSDATE,
    is_available NUMBER(1) NOT NULL,
    CONSTRAINT ck_employee_avail CHECK (is_available IN (0, 1))
);

CREATE TABLE Donors (
    donor_id NUMBER(12) CONSTRAINT pk_donors PRIMARY KEY,
    donor_name VARCHAR2(100) NOT NULL,
    donor_types VARCHAR2(50) NOT NULL,
    phone VARCHAR2(20) NOT NULL,
    address VARCHAR2(200) NOT NULL
);

CREATE TABLE Beneficiaries (
    beneficiary_id NUMBER(12) CONSTRAINT pk_beneficiaries PRIMARY KEY,
    full_name VARCHAR2(100) NOT NULL,
    national_id VARCHAR2(20) NOT NULL UNIQUE,
    beneficiary_type VARCHAR2(50) NOT NULL,
    gender VARCHAR2(10) NOT NULL,
    birth_date DATE NOT NULL,
    family_members NUMBER(10) NOT NULL,
    phone VARCHAR2(20) NOT NULL,
    address VARCHAR2(200) NOT NULL,
    CONSTRAINT ck_beneficiary_family CHECK (family_members >= 0),
    CONSTRAINT ck_beneficiary_gender CHECK (gender IN ('Male', 'Female'))
);

CREATE TABLE Donation_Types (
    donation_type_id NUMBER(12) CONSTRAINT pk_donation_types PRIMARY KEY,
    type_name VARCHAR2(100) NOT NULL,
    description VARCHAR2(500)
);

CREATE TABLE Donations (
    donation_id NUMBER(12) CONSTRAINT pk_donations PRIMARY KEY,
    donor_id NUMBER(12),
    donation_date DATE DEFAULT SYSDATE,
    method VARCHAR2(50),
    donation_amount NUMBER(10,2) NOT NULL,
    CONSTRAINT ck_donation_amount CHECK (donation_amount >= 0),
    CONSTRAINT fk_donations_donor FOREIGN KEY (donor_id) REFERENCES Donors(donor_id) ON DELETE SET NULL
);

CREATE TABLE Aid_Requests (
    request_id NUMBER(12) CONSTRAINT pk_aid_requests PRIMARY KEY,
    beneficiary_id NUMBER(12),
    employee_id NUMBER(12),
    request_date DATE DEFAULT SYSDATE,
    request_status VARCHAR2(50) NOT NULL,
    notes VARCHAR2(500),
    CONSTRAINT fk_requests_beneficiary FOREIGN KEY (beneficiary_id) REFERENCES Beneficiaries(beneficiary_id),
    CONSTRAINT fk_requests_employee FOREIGN KEY (employee_id) REFERENCES Employees(employee_id) ON DELETE SET NULL
);

CREATE TABLE Donation_Details (
    donation_id NUMBER(12),
    donation_type_id NUMBER(12),
    amount NUMBER(10,2) NOT NULL,
    description VARCHAR2(500),
    CONSTRAINT pk_donation_details PRIMARY KEY (donation_id, donation_type_id),
    CONSTRAINT ck_donation_details_amount CHECK (amount >= 0),
    CONSTRAINT fk_donation_details_donation FOREIGN KEY (donation_id) REFERENCES Donations(donation_id) ON DELETE CASCADE,
    CONSTRAINT fk_donation_details_type FOREIGN KEY (donation_type_id) REFERENCES Donation_Types(donation_type_id)
);

CREATE TABLE Request_Aid_Details (
    request_id NUMBER(12),
    aid_type_id NUMBER(12),
    estimated_qty NUMBER(10),
    estimated_amount NUMBER(10,2),
    CONSTRAINT pk_request_aid_details PRIMARY KEY (request_id, aid_type_id),
    CONSTRAINT ck_request_est_qty CHECK (estimated_qty >= 0),
    CONSTRAINT ck_request_est_amount CHECK (estimated_amount >= 0),
    CONSTRAINT fk_request_details_request FOREIGN KEY (request_id) REFERENCES Aid_Requests(request_id) ON DELETE CASCADE,
    CONSTRAINT fk_request_details_type FOREIGN KEY (aid_type_id) REFERENCES Aid_Types(aid_type_id)
);

CREATE TABLE Aid_Distributions (
    distribution_id NUMBER(12) CONSTRAINT pk_aid_distributions PRIMARY KEY,
    request_id NUMBER(12),
    beneficiary_id NUMBER(12),
    delivered_by_empid NUMBER(12),
    total_amount NUMBER(10,2) NOT NULL,
    distribution_date DATE DEFAULT SYSDATE,
    CONSTRAINT ck_distribution_amount CHECK (total_amount >= 0),
    CONSTRAINT fk_distribution_request FOREIGN KEY (request_id) REFERENCES Aid_Requests(request_id),
    CONSTRAINT fk_distribution_beneficiary FOREIGN KEY (beneficiary_id) REFERENCES Beneficiaries(beneficiary_id),
    CONSTRAINT fk_distribution_employee FOREIGN KEY (delivered_by_empid) REFERENCES Employees(employee_id) ON DELETE SET NULL
);

CREATE TABLE Distribution_Inventory (
    distribution_id NUMBER(12),
    item_id NUMBER(12),
    distributed_qty NUMBER(10) NOT NULL,
    CONSTRAINT pk_distribution_inventory PRIMARY KEY (distribution_id, item_id),
    CONSTRAINT ck_distributed_qty CHECK (distributed_qty > 0),
    CONSTRAINT fk_dist_inventory_distribution FOREIGN KEY (distribution_id) REFERENCES Aid_Distributions(distribution_id) ON DELETE CASCADE,
    CONSTRAINT fk_dist_inventory_item FOREIGN KEY (item_id) REFERENCES Inventory(item_id)
);
