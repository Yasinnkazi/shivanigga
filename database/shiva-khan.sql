-- ============================================================
-- CarePoint - Hospital management database for SQL Injection lab
-- Author: Shiva Khan | TY B.Sc. Computer Science
--
-- SQLite 3 compatible schema + seed data (consumed by database.py).
--
-- WARNING: This database powers an intentionally vulnerable hospital
-- system designed ONLY for educational demonstrations of SQL Injection
-- in a controlled laboratory environment.
-- ============================================================

DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS lab_reports;
DROP TABLE IF EXISTS medicines;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS admins;
DROP TABLE IF EXISTS doctors;

-- ------------------------------------------------------------
-- Table: doctors
-- ------------------------------------------------------------
CREATE TABLE doctors (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username VARCHAR(50) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  specialization VARCHAR(80),
  phone VARCHAR(20)
);

-- ------------------------------------------------------------
-- Table: admins
-- ------------------------------------------------------------
CREATE TABLE admins (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username VARCHAR(50) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  role VARCHAR(50)
);

-- ------------------------------------------------------------
-- Table: patients
-- ------------------------------------------------------------
CREATE TABLE patients (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  patient_id VARCHAR(20) UNIQUE NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  age INTEGER,
  gender VARCHAR(10),
  blood_group VARCHAR(5),
  disease VARCHAR(100),
  department VARCHAR(80),
  room VARCHAR(20),
  admitted_on DATE,
  doctor_id INTEGER
);

-- ------------------------------------------------------------
-- Table: medicines
-- ------------------------------------------------------------
CREATE TABLE medicines (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name VARCHAR(100) NOT NULL,
  generic_name VARCHAR(100),
  company VARCHAR(80),
  price REAL,
  stock INTEGER,
  expiry DATE
);

-- ------------------------------------------------------------
-- Table: lab_reports
-- ------------------------------------------------------------
CREATE TABLE lab_reports (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  report_code VARCHAR(20) UNIQUE NOT NULL,
  patient_id VARCHAR(20) NOT NULL,
  test_name VARCHAR(100) NOT NULL,
  result VARCHAR(50),
  units VARCHAR(20),
  reference_range VARCHAR(50),
  reported_by VARCHAR(100)
);

-- ------------------------------------------------------------
-- Table: appointments
-- ------------------------------------------------------------
CREATE TABLE appointments (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  token VARCHAR(20) UNIQUE NOT NULL,
  patient_id VARCHAR(20) NOT NULL,
  doctor_id INTEGER NOT NULL,
  visit_date DATE,
  visit_time VARCHAR(10),
  status VARCHAR(30)
);

-- ============================================================
-- SEED DATA
-- ============================================================

-- Doctors -----------------------------------------------------
INSERT INTO doctors (username, password, full_name, specialization, phone) VALUES
('drrao',   'medic123', 'Dr. Anil Rao',      'Cardiology',         '9810022001'),
('drsinha', 'medic123', 'Dr. Priya Sinha',   'Neurology',          '9810022002'),
('drpatil', 'medic123', 'Dr. Sumit Patil',   'Orthopaedics',       '9810022003'),
('drjoshi', 'medic123', 'Dr. Neha Joshi',    'Paediatrics',        '9810022004'),
('drmalik', 'medic123', 'Dr. Faisal Malik',  'General Medicine',   '9810022005'),
('drkumar', 'medic123', 'Dr. Ramesh Kumar',  'Dermatology',        '9810022006');

-- Admins ------------------------------------------------------
INSERT INTO admins (username, password, full_name, role) VALUES
('hospadmin', 'care@2026', 'Vikram Shah',   'Hospital Administrator'),
('pharmhead', 'pharma123', 'Sneha Iyer',    'Pharmacy Head'),
('labsuper',  'lab@2026',  'Farhan Ali',    'Lab Supervisor');

-- Patients ----------------------------------------------------
INSERT INTO patients (patient_id, full_name, age, gender, blood_group, disease, department, room, admitted_on, doctor_id) VALUES
('P-2026-001', 'Ramesh Bhosale',  52, 'M', 'O+',  'Hypertension',   'Cardiology',     '201', '2026-05-01', 1),
('P-2026-002', 'Suman Kulkarni',  34, 'F', 'A+',  'Migraine',       'Neurology',      '204', '2026-05-02', 2),
('P-2026-003', 'Irfan Shaikh',    45, 'M', 'B+',  'Arthritis',      'Orthopaedics',   '208', '2026-05-02', 3),
('P-2026-004', 'Kavita Pawar',    28, 'F', 'AB+', 'Asthma',         'General Medicine','212', '2026-05-03', 5),
('P-2026-005', 'Deepak Chavan',   61, 'M', 'O-',  'Diabetes',       'General Medicine','215', '2026-05-04', 5),
('P-2026-006', 'Ritika Sahu',     7,  'F', 'A-',  'Viral Fever',    'Paediatrics',    '218', '2026-05-04', 4),
('P-2026-007', 'Manoj Yadav',     39, 'M', 'B-',  'Eczema',         'Dermatology',    '221', '2026-05-05', 6),
('P-2026-008', 'Seema Naik',      55, 'F', 'O+',  'Cardiac Arrhythmia','Cardiology',  '202', '2026-05-06', 1),
('P-2026-009', 'Akash Deshmukh',  30, 'M', 'A+',  'Head Injury',    'Neurology',      '205', '2026-05-07', 2),
('P-2026-010', 'Farzana Khan',    42, 'F', 'AB-', 'Gastritis',      'General Medicine','216', '2026-05-08', 5);

-- Medicines ---------------------------------------------------
INSERT INTO medicines (name, generic_name, company, price, stock, expiry) VALUES
('Metformin',        'Metformin',          'BioCare',     45.50, 120, '2027-06-30'),
('Amlodipine',       'Amlodipine',         'CardioHealth', 38.00, 90,  '2027-04-30'),
('Paracetamol',      'Paracetamol',        'MediPlus',     12.00, 500, '2027-12-31'),
('Amoxicillin',      'Amoxicillin',        'AntibioX',     65.00, 80,  '2026-11-30'),
('Salbutamol',       'Salbutamol',         'RespiraLab',   55.50, 60,  '2027-03-31'),
('Cetirizine',       'Cetirizine',         'AllerSafe',    18.00, 200, '2027-09-30'),
('Omeprazole',       'Omeprazole',         'GastroCare',   42.00, 110, '2027-05-31'),
('Ceftriaxone',      'Ceftriaxone',        'InjectionX',   95.00, 45,  '2026-10-31'),
('Diclofenac Gel',   'Diclofenac',         'OrthoRelief',  28.50, 75,  '2027-01-31'),
('Azithromycin',     'Azithromycin',       'AntibioX',     88.00, 65,  '2027-02-28');

-- Lab reports ------------------------------------------------
INSERT INTO lab_reports (report_code, patient_id, test_name, result, units, reference_range, reported_by) VALUES
('LAB-501', 'P-2026-001', 'Blood Pressure', '150/95', 'mmHg',  '< 120/80', 'Farhan Ali'),
('LAB-502', 'P-2026-001', 'Fasting Glucose', '128', 'mg/dL', '70-110',   'Farhan Ali'),
('LAB-503', 'P-2026-002', 'MRI Brain', 'Normal', '', '',               'Dr. Priya Sinha'),
('LAB-504', 'P-2026-004', 'Peak Flow', '340', 'L/min', '350-600',      'Sneha Iyer'),
('LAB-505', 'P-2026-005', 'HbA1c', '8.2', '%', '4-5.6',               'Farhan Ali'),
('LAB-506', 'P-2026-008', 'ECG', 'Irregular rhythm', '', '',           'Dr. Anil Rao'),
('LAB-507', 'P-2026-009', 'CT Head', 'Subdural hematoma', '', '',      'Dr. Priya Sinha'),
('LAB-508', 'P-2026-010', 'Lipid Profile', 'LDL 165', 'mg/dL', '<100', 'Sneha Iyer');

-- Appointments ------------------------------------------------
INSERT INTO appointments (token, patient_id, doctor_id, visit_date, visit_time, status) VALUES
('APT-901', 'P-2026-001', 1, '2026-05-10', '10:00', 'Completed'),
('APT-902', 'P-2026-003', 3, '2026-05-10', '11:30', 'Completed'),
('APT-903', 'P-2026-004', 5, '2026-05-11', '09:00', 'Completed'),
('APT-904', 'P-2026-006', 4, '2026-05-11', '12:00', 'Completed'),
('APT-905', 'P-2026-007', 6, '2026-05-12', '16:00', 'Scheduled'),
('APT-906', 'P-2026-002', 2, '2026-05-13', '10:30', 'Scheduled');
