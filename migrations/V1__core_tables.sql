-- ============================================
-- V1: Core Application Tables
-- ============================================

CREATE TABLE students (
    student_id  SERIAL PRIMARY KEY,
    full_name   VARCHAR(150) NOT NULL,
    email       VARCHAR(150) UNIQUE
);

CREATE TABLE enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id    INTEGER NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
    course_name   VARCHAR(150) NOT NULL,
    enrolled_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO students (full_name, email) VALUES
    ('Kofi Mensah', 'kofi.mensah@example.com'),
    ('Nia Kamau', 'nia.kamau@example.com'),
    ('Tariq Diallo', 'tariq.diallo@example.com');
