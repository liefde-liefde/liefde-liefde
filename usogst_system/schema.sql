-- Reference schema INFERRED from the queries in the PHP files.
-- Skip this if your sol_system_db already exists and matches.
CREATE DATABASE IF NOT EXISTS sol_system_db CHARACTER SET utf8mb4;
USE sol_system_db;

CREATE TABLE organizations (
  id INT AUTO_INCREMENT PRIMARY KEY,
  org_name VARCHAR(150) NOT NULL,
  acronym VARCHAR(20) NOT NULL,
  adviser VARCHAR(120) NOT NULL,
  president VARCHAR(120) NOT NULL,
  student_id VARCHAR(50) NOT NULL,
  email VARCHAR(120) NOT NULL,
  contact_no VARCHAR(30) NOT NULL,
  logo VARCHAR(255) NULL DEFAULT NULL,         -- file name only; file lives in assets/uploads/org_logos/
  course_year_sec VARCHAR(100) NULL DEFAULT NULL, -- chairman's course, year & section (set on the Org Profile page)
  status ENUM('active','inactive') NOT NULL DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(60) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,              -- password_hash() output
  role ENUM('admin','org') NOT NULL,
  org_id INT NULL,
  name VARCHAR(150) NOT NULL,
  FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE
);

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
  FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE
);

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
  control_no VARCHAR(40) NULL,                          -- control no. of the student, e.g. SOL-2026-0003-01
  course VARCHAR(50) NULL,                              --course of student, (select course)
  year_section VARCHAR(50) NULL,                       -- student's year & section (added by the org)
  target_amount DECIMAL(12,2) NOT NULL DEFAULT 0,      -- tentative amount assigned to the student
  proof_photo VARCHAR(255) NULL,                       -- photo proof file name (assets/uploads/return_proofs/)
  FOREIGN KEY (request_id) REFERENCES solicitation_requests(id) ON DELETE CASCADE
);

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
);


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
) CHARACTER SET utf8mb4;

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
);

-- ---------------------------------------------------------------------------
-- ALREADY HAVE THE DATABASE? Do NOT re-run the CREATE TABLE statements above.
-- Run only these on your existing sol_system_db (each is safe to skip if it
-- already exists; the PHP pages also create them automatically):
--
--   ALTER TABLE organizations DROP COLUMN department;
--   ALTER TABLE organizations ADD COLUMN logo VARCHAR(255) NULL DEFAULT NULL AFTER contact_no;
--   ALTER TABLE organizations ADD COLUMN course_year_sec VARCHAR(100) NULL DEFAULT NULL;
--
--   ALTER TABLE solicitation_returns CREATE DATABASE IF NOT EXISTS sol_system_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sol_system_db;

CREATE TABLE IF NOT EXISTS organizations (
  id INT AUTO_INCREMENT PRIMARY KEY,
  org_name VARCHAR(150) NOT NULL,
  acronym VARCHAR(20) NOT NULL,
  adviser VARCHAR(120) NOT NULL,
  president VARCHAR(120) NOT NULL,
  student_id VARCHAR(50) NOT NULL,
  email VARCHAR(120) NOT NULL,
  contact_no VARCHAR(30) NOT NULL,
  logo VARCHAR(255) NULL DEFAULT NULL,
  course_year_sec VARCHAR(100) NULL DEFAULT NULL,
  status ENUM('active','inactive') NOT NULL DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(60) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role ENUM('admin','org') NOT NULL,
  org_id INT NULL,
  name VARCHAR(150) NOT NULL,
  CONSTRAINT fk_users_org FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS solicitation_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  control_no VARCHAR(30) NOT NULL UNIQUE,
  org_id INT NOT NULL,
  event_name VARCHAR(200) NOT NULL,
  purpose TEXT NOT NULL,
  target_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  datereq DATE NOT NULL,
  date_needed DATE NOT NULL,
  status ENUM('pending','approved','denied') NOT NULL DEFAULT 'pending',
  admin_remarks TEXT NULL,
  approved_by VARCHAR(150) NULL,
  approved_at DATETIME NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_requests_org FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS solicitation_returns (
  id INT AUTO_INCREMENT PRIMARY KEY,
  request_id INT NOT NULL,
  student_name VARCHAR(150) NOT NULL,
  student_id VARCHAR(30) NULL,
  papers_returned ENUM('yes','no') NOT NULL DEFAULT 'no',
  date_returned DATE NULL,
  amount_collected DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  receipt_no VARCHAR(50) NULL,
  remarks TEXT NULL,
  audit_status ENUM('pending_audit','audited','discrepancy') NOT NULL DEFAULT 'pending_audit',
  control_no VARCHAR(40) NULL,
  course VARCHAR(50) NULL,
  year_section VARCHAR(50) NULL,
  target_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  proof_photo VARCHAR(255) NULL,
  CONSTRAINT fk_returns_request FOREIGN KEY (request_id) REFERENCES solicitation_requests(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS funds_audit (
  id INT AUTO_INCREMENT PRIMARY KEY,
  org_id INT NOT NULL,
  request_id INT NOT NULL UNIQUE,
  audited_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  audit_status ENUM('audited','pending','discrepancy') NOT NULL DEFAULT 'pending',
  audit_notes TEXT NULL,
  audited_by VARCHAR(150) NOT NULL,
  audited_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_audit_org FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE,
  CONSTRAINT fk_audit_request FOREIGN KEY (request_id) REFERENCES solicitation_requests(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS org_members (
  id INT AUTO_INCREMENT PRIMARY KEY,
  org_id INT NOT NULL,
  student_id VARCHAR(50) NOT NULL,
  name VARCHAR(150) NOT NULL,
  department VARCHAR(50) NOT NULL DEFAULT '',
  year_section VARCHAR(50) NOT NULL DEFAULT '',
  position VARCHAR(100) NOT NULL DEFAULT 'Member',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_org_members_org (org_id),
  CONSTRAINT fk_members_org FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS notifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  org_id INT NOT NULL,
  request_id INT NULL,
  type ENUM('approved','denied') NOT NULL,
  title VARCHAR(200) NOT NULL,
  message TEXT NOT NULL,
  is_read TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_org_read (org_id, is_read),
  CONSTRAINT fk_notifications_org FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- DEMO ACCOUNTS & SAMPLE DATA
-- Admin login: username = admin      | password = Admin@123
-- Org login:   username = demo_org   | password = Org@123
-- ---------------------------------------------------------------------------

INSERT INTO users (username, password, role, org_id, name)
VALUES (
  'admin',
  '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', -- replace with your own generated hash if needed
  'admin',
  NULL,
  'Office of Student Affairs'
)
ON DUPLICATE KEY UPDATE name = VALUES(name);

INSERT INTO organizations (
  org_name, acronym, adviser, president, student_id, email, contact_no, logo, course_year_sec, status
)
VALUES (
  'Bacolod Information Systems Society',
  'BISS',
  'Prof. Maria Santos',
  'Alex Rivera',
  '22-0101',
  'biss.demo@bcc.edu.ph',
  '+63 912 345 6789',
  NULL,
  'BSIS 3-A',
  'active'
);

SET @demo_org_id = LAST_INSERT_ID();

INSERT INTO users (username, password, role, org_id, name)
VALUES (
  'demo_org',
  '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', -- replace with your own generated hash if needed
  'org',
  @demo_org_id,
  'Alex Rivera (BISS President)'
)
ON DUPLICATE KEY UPDATE org_id = VALUES(org_id), name = VALUES(name);

INSERT INTO org_members (org_id, student_id, name, department, year_section, position)
VALUES
  (@demo_org_id, '22-0101', 'Alex Rivera', 'BSIS', '3-A', 'President'),
  (@demo_org_id, '22-0102', 'Jamie Cruz', 'BSIS', '3-A', 'Treasurer');

INSERT INTO solicitation_requests (
  control_no, org_id, event_name, purpose, target_amount, datereq, date_needed, status, admin_remarks, approved_by, approved_at
)
VALUES (
  'SOL-2026-0001',
  @demo_org_id,
  'Campus Tech & Outreach Drive',
  'Fundraising for community learning kits and student seminar materials.',
  15000.00,
  CURDATE(),
  DATE_ADD(CURDATE(), INTERVAL 14 DAY),
  'approved',
  'Approved subject to post-event return of letters and audited funds.',
  'Dean of Student Affairs',
  NOW()
)
ON DUPLICATE KEY UPDATE event_name = VALUES(event_name);

SELECT id INTO @demo_req_id FROM solicitation_requests WHERE control_no = 'SOL-2026-0001' LIMIT 1;

INSERT INTO solicitation_returns (
  request_id, control_no, student_name, student_id, course, year_section,
  papers_returned, date_returned, amount_collected, receipt_no, remarks, audit_status, target_amount, proof_photo
)
SELECT
  @demo_req_id,
  'SOL-2026-0001-01',
  'Jamie Cruz',
  '22-0102',
  'BSIS',
  '3-A',
  'no',
  NULL,
  0.00,
  NULL,
  NULL,
  'pending_audit',
  0.00,
  NULL
WHERE @demo_req_id IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM solicitation_returns WHERE control_no = 'SOL-2026-0001-01'); COLUMN control_no VARCHAR(40) NULL,
--     ADD COLUMN year_section VARCHAR(50) NULL,
--     ADD COLUMN target_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
--     ADD COLUMN proof_photo VARCHAR(255) NULL;
--
--   CREATE TABLE IF NOT EXISTS notifications ( ...same definition as above... );
-- ---------------------------------------------------------------------------

-- First admin: generate a hash with  php -r "echo password_hash('YourPassword', PASSWORD_DEFAULT);"
-- INSERT INTO users (username, password, role, org_id, name)
-- VALUES ('admin', '<paste hash here>', 'admin', NULL, 'Office of Student Affairs');