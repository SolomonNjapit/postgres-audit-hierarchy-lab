-- ============================================
-- Audit Log Test Script
-- ============================================

-- 1. Update a student's name
UPDATE students SET full_name = 'Kofi M.' WHERE student_id = 1;

-- 2. Delete a student record
DELETE FROM students WHERE student_id = 3;

-- 3. Query the audit trail
SELECT tbl, op,
       old_row->>'full_name' AS was,
       new_row->>'full_name' AS now,
       at
FROM audit_log
ORDER BY at DESC;
