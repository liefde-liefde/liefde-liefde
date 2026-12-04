-- =====================================================================
--  BCC USOGSTS  -  FRESH DATABASE  (with demo admin + demo organization)
--
--  Import this ONE file (phpMyAdmin > Import, or paste in the SQL tab).
--  WARNING: it DROPS the whole `sol_system_db` database first, so all
--  tables and data in it are deleted and rebuilt. No manual dropping needed.
--
--  Demo logins created at the bottom:
--      Admin         demo_admin  /  admin123
--      Organization  demo_org    /  org12345
-- =====================================================================

DROP DATABASE IF EXISTS sol_system_db;
CREATE DATABASE sol_system_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sol_system_db;
SET NAMES utf8mb4;

CREATE TABLE organizations (
  id INT AUTO_INCREMENT PRIMARY KEY,
  org_name VARCHAR(150) NOT NULL,
  acronym VARCHAR(20) NOT NULL,
  adviser VARCHAR(120) NOT NULL,
  president VARCHAR(120) NOT NULL,
  student_id VARCHAR(50) NOT NULL,
  email VARCHAR(120) NOT NULL,
  contact_no VARCHAR(30) NOT NULL,
  logo VARCHAR(255) NULL DEFAULT NULL,            -- file name only; file lives in assets/uploads/org_logos/
  course_year_sec VARCHAR(100) NULL DEFAULT NULL, -- chairman's course, year & section (set on the Org Profile page)
  status ENUM('active','inactive') NOT NULL DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(60) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,                 -- password_hash() output
  role ENUM('admin','org') NOT NULL,
  org_id INT NULL,
  name VARCHAR(150) NOT NULL,
  FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE solicitation_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  control_no VARCHAR(30) NOT NULL UNIQUE,
  org_id INT NOT NULL,
  event_name VARCHAR(200) NOT NULL,
  purpose TEXT NOT NULL,
  target_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  datereq DATE NOT NULL,
  date_needed DATE NOT NULL,
  status ENUM('pending','approved','denied') NOT NULL DEFAULT 'pending',
  admin_remarks TEXT NULL,
  approved_by VARCHAR(150) NULL,
  approved_at DATETIME NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_req_org (org_id),
  INDEX idx_req_status (status),
  INDEX idx_req_datereq (datereq),
  FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE solicitation_returns (
  id INT AUTO_INCREMENT PRIMARY KEY,
  request_id INT NOT NULL,
  student_name VARCHAR(150) NOT NULL,
  student_id VARCHAR(30) NULL,
  papers_returned ENUM('yes','no') NOT NULL DEFAULT 'no',
  date_returned DATE NULL,
  amount_collected DECIMAL(12,2) NOT NULL DEFAULT 0,
  receipt_no VARCHAR(50) NULL,
  remarks TEXT NULL,
  audit_status ENUM('pending_audit','audited','discrepancy') NOT NULL DEFAULT 'pending_audit',
  control_no VARCHAR(40) NULL,                       -- control no. of the student, e.g. SOL-2026-0003-01
  year_section VARCHAR(50) NULL,                     -- student's year & section (added by the org)
  target_amount DECIMAL(12,2) NOT NULL DEFAULT 0,    -- tentative amount assigned to the student
  proof_photo VARCHAR(255) NULL,                     -- photo proof file name (assets/uploads/return_proofs/)
  INDEX idx_ret_request (request_id),
  INDEX idx_ret_date (date_returned),
  FOREIGN KEY (request_id) REFERENCES solicitation_requests(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE funds_audit (
  id INT AUTO_INCREMENT PRIMARY KEY,
  org_id INT NOT NULL,
  request_id INT NOT NULL UNIQUE,
  audited_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  audit_status ENUM('audited','pending','discrepancy') NOT NULL DEFAULT 'pending',
  audit_notes TEXT NULL,
  audited_by VARCHAR(150) NOT NULL,
  audited_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE,
  FOREIGN KEY (request_id) REFERENCES solicitation_requests(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE org_directory (       -- officers and members of an organization
  id INT AUTO_INCREMENT PRIMARY KEY,
  student_id VARCHAR(50) NOT NULL,
  org_id INT NOT NULL,
  `type` ENUM('officer','member') NOT NULL DEFAULT 'member',
  `position` VARCHAR(100) NULL,    -- Chairman, Vice Chairman... (officers only)
  full_name VARCHAR(150) NOT NULL,
  department VARCHAR(100) NOT NULL,
  year_section VARCHAR(30) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_org_directory_org (org_id),
  FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE org_members (         -- members listed on the Org Profile page (created by org/profile.php)
  id INT AUTO_INCREMENT PRIMARY KEY,
  org_id VARCHAR(50) NOT NULL,
  student_id VARCHAR(50) NOT NULL,
  name VARCHAR(150) NOT NULL,
  department VARCHAR(50) NOT NULL DEFAULT '',
  year_section VARCHAR(50) NOT NULL DEFAULT '',
  position VARCHAR(100) NOT NULL DEFAULT 'Member',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_org_members_org (org_id)
) ENGINE=InnoDB CHARACTER SET utf8mb4;

CREATE TABLE notifications (       -- approve / deny updates shown to the organization
  id INT AUTO_INCREMENT PRIMARY KEY,
  org_id INT NOT NULL,
  request_id INT NULL,
  type ENUM('approved','denied') NOT NULL,
  title VARCHAR(200) NOT NULL,
  message TEXT NOT NULL,
  is_read TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_org_read (org_id, is_read)
) ENGINE=InnoDB;

-- =====================================================================
--  DEMO DATA
-- =====================================================================

-- Demo organization
INSERT INTO organizations (org_name, acronym, adviser, president, student_id, email, contact_no, course_year_sec)
VALUES ('Demo Student Organization', 'DEMO', 'Prof. Maria Santos', 'Juan Dela Cruz', '2023-00001',
        'demo@bcc.edu.ph', '0917 000 0000', 'BSIT 3-A');
SET @org_id = LAST_INSERT_ID();

-- Demo accounts (passwords are bcrypt hashes of admin123 / org12345)
INSERT INTO users (username, password, role, org_id, name) VALUES
 ('demo_admin', '$2y$10$Ygw2de77ak5HG.tJC4tjJ.MiEqEEGnCr9AOIcqz8myr5Z9RWnUMnG', 'admin', NULL,    'Demo Admin (Student Affairs)'),
 ('demo_org',   '$2y$10$VDxWgehEUE2eIpLm5VZQkeQ3N2CmIakuWrr8lw.Li7n6j8NXx3UDq', 'org',   @org_id, 'Juan Dela Cruz (DEMO President)');

-- Sample solicitation requests: approved, pending, denied
INSERT INTO solicitation_requests
 (control_no, org_id, event_name, purpose, target_amount, datereq, date_needed, status, admin_remarks, approved_by, approved_at)
VALUES
 ('SOL-DEMO-0001', @org_id, 'Tech Summit 2026',
  'Funds for speakers, venue and food during the annual tech summit.', 15000,
  DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 10 DAY),
  'approved', 'Approved as per Office of Student Affairs guidelines.', 'Dean of Student Affairs',
  DATE_SUB(NOW(), INTERVAL 15 DAY));
SET @req_ok = LAST_INSERT_ID();

INSERT INTO solicitation_requests
 (control_no, org_id, event_name, purpose, target_amount, datereq, date_needed, status, admin_remarks, approved_by, approved_at)
VALUES
 ('SOL-DEMO-0002', @org_id, 'Coding Bootcamp',
  'Learning materials and certificates for 40 student participants.', 8000,
  DATE_SUB(CURDATE(), INTERVAL 2 DAY), DATE_ADD(CURDATE(), INTERVAL 25 DAY),
  'pending', NULL, NULL, NULL),
 ('SOL-DEMO-0003', @org_id, 'Org Anniversary Party', 'Party expenses.', 5000,
  DATE_SUB(CURDATE(), INTERVAL 12 DAY), DATE_ADD(CURDATE(), INTERVAL 5 DAY),
  'denied', 'Not aligned with approved student activities; please add a detailed budget.', 'Dean of Student Affairs',
  DATE_SUB(NOW(), INTERVAL 9 DAY));

-- Sample returned papers for the approved drive
INSERT INTO solicitation_returns
 (request_id, student_name, student_id, papers_returned, date_returned, amount_collected, receipt_no, remarks,
  audit_status, control_no, year_section, target_amount)
VALUES
 (@req_ok, 'Ana Reyes',  '2023-10011', 'yes', DATE_SUB(CURDATE(), INTERVAL 3 DAY), 2500, 'OR-00101', 'All papers returned.',
  'audited',       'SOL-DEMO-0001-01', '3-A', 2500),
 (@req_ok, 'Mark Lopez', '2023-10024', 'yes', DATE_SUB(CURDATE(), INTERVAL 2 DAY), 1800, 'OR-00102', '',
  'pending_audit', 'SOL-DEMO-0001-02', '2-B', 2000),
 (@req_ok, 'Lea Garcia', '2023-10037', 'no',  NULL, 0, '', 'Papers not yet returned.',
  'pending_audit', 'SOL-DEMO-0001-03', '1-C', 2000);

-- Sample officers and members
INSERT INTO org_directory (student_id, org_id, `type`, `position`, full_name, department, year_section) VALUES
 ('2023-00001', @org_id, 'officer', 'Chairman',      'Juan Dela Cruz', 'BSIT', '3-A'),
 ('2023-00002', @org_id, 'officer', 'Vice Chairman', 'Maria Cruz',     'BSIT', '3-A'),
 ('2023-10011', @org_id, 'member',  NULL,            'Ana Reyes',      'BSIT', '3-A'),
 ('2023-10024', @org_id, 'member',  NULL,            'Mark Lopez',     'BSIT', '2-B');