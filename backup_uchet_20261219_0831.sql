-- Резервная копия БД «Учёт успеваемости в колледже»
-- Создана: 2026-12-19 08:31:03
-- Восстановление: DbTool.exe restore <файл> (или перетащить файл на DbTool.exe),
-- либо выполнить весь файл в Supabase SQL Editor / psql -f. Существующие таблицы будут удалены и пересозданы.
-- Файл содержит хэши паролей пользователей: храните его в надёжном месте.

BEGIN;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS absences CASCADE;
DROP TABLE IF EXISTS grades CASCADE;
DROP TABLE IF EXISTS assignments CASCADE;
DROP TABLE IF EXISTS disciplines CASCADE;
DROP TABLE IF EXISTS teachers CASCADE;
DROP TABLE IF EXISTS students CASCADE;
DROP TABLE IF EXISTS student_groups CASCADE;
DROP TABLE IF EXISTS specialties CASCADE;

CREATE TABLE specialties (
    specialty_id SERIAL PRIMARY KEY,
    code VARCHAR(16) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL
);
CREATE TABLE student_groups (
    group_id SERIAL PRIMARY KEY,
    name VARCHAR(16) NOT NULL UNIQUE,
    course_no SMALLINT NOT NULL CHECK (course_no BETWEEN 1 AND 4),
    specialty_id INT NOT NULL REFERENCES specialties(specialty_id)
);
CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,
    last_name VARCHAR(50) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    birth_date DATE,
    group_id INT NOT NULL REFERENCES student_groups(group_id)
);
CREATE TABLE teachers (
    teacher_id SERIAL PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    position VARCHAR(60)
);
CREATE TABLE disciplines (
    discipline_id SERIAL PRIMARY KEY,
    name VARCHAR(120) NOT NULL UNIQUE,
    hours SMALLINT NOT NULL CHECK (hours > 0)
);
CREATE TABLE assignments (
    assignment_id SERIAL PRIMARY KEY,
    group_id INT NOT NULL REFERENCES student_groups(group_id),
    discipline_id INT NOT NULL REFERENCES disciplines(discipline_id),
    teacher_id INT NOT NULL REFERENCES teachers(teacher_id),
    semester SMALLINT NOT NULL CHECK (semester BETWEEN 1 AND 8),
    UNIQUE (group_id, discipline_id, semester)
);
CREATE TABLE grades (
    grade_id SERIAL PRIMARY KEY,
    student_id INT NOT NULL REFERENCES students(student_id),
    assignment_id INT NOT NULL REFERENCES assignments(assignment_id),
    grade_date DATE NOT NULL DEFAULT CURRENT_DATE,
    value SMALLINT NOT NULL CHECK (value BETWEEN 2 AND 5),
    control_type VARCHAR(30) NOT NULL DEFAULT 'Текущий'
        CHECK (control_type IN ('Текущий', 'Рубежный', 'Зачёт', 'Экзамен'))
);
CREATE TABLE absences (
    absence_id SERIAL PRIMARY KEY,
    student_id INT NOT NULL REFERENCES students(student_id),
    assignment_id INT NOT NULL REFERENCES assignments(assignment_id),
    absence_date DATE NOT NULL,
    hours SMALLINT NOT NULL DEFAULT 2 CHECK (hours BETWEEN 1 AND 8),
    is_excused BOOLEAN NOT NULL DEFAULT FALSE
);
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    login VARCHAR(40) NOT NULL UNIQUE,
    password_hash CHAR(64) NOT NULL,
    salt CHAR(16) NOT NULL,
    role VARCHAR(10) NOT NULL CHECK (role IN ('admin', 'teacher', 'student')),
    teacher_id INT REFERENCES teachers(teacher_id),
    student_id INT REFERENCES students(student_id)
);
CREATE INDEX ix_students_group ON students(group_id);
CREATE INDEX ix_grades_student ON grades(student_id, assignment_id);
CREATE INDEX ix_absences_student ON absences(student_id, assignment_id);

-- specialties: 2
INSERT INTO specialties ("specialty_id", "code", "name") VALUES (1, '09.02.07', 'Информационные системы и программирование');
INSERT INTO specialties ("specialty_id", "code", "name") VALUES (2, '09.02.06', 'Сетевое и системное администрирование');
SELECT setval(pg_get_serial_sequence('specialties', 'specialty_id'), COALESCE((SELECT MAX(specialty_id) FROM specialties), 1), (SELECT COUNT(*) > 0 FROM specialties));

-- student_groups: 3
INSERT INTO student_groups ("group_id", "name", "course_no", "specialty_id") VALUES (1, 'ИС-414', 4, 1);
INSERT INTO student_groups ("group_id", "name", "course_no", "specialty_id") VALUES (2, 'ИС-312', 3, 1);
INSERT INTO student_groups ("group_id", "name", "course_no", "specialty_id") VALUES (3, 'ТМ-205', 2, 2);
SELECT setval(pg_get_serial_sequence('student_groups', 'group_id'), COALESCE((SELECT MAX(group_id) FROM student_groups), 1), (SELECT COUNT(*) > 0 FROM student_groups));

-- students: 5
INSERT INTO students ("student_id", "last_name", "first_name", "middle_name", "birth_date", "group_id") VALUES (1, 'Пожидаев', 'Евгений', 'Александрович', '2005-03-15', 1);
INSERT INTO students ("student_id", "last_name", "first_name", "middle_name", "birth_date", "group_id") VALUES (2, 'Иванов', 'Иван', 'Иванович', '2005-01-10', 1);
INSERT INTO students ("student_id", "last_name", "first_name", "middle_name", "birth_date", "group_id") VALUES (3, 'Петров', 'Пётр', 'Петрович', '2005-07-20', 1);
INSERT INTO students ("student_id", "last_name", "first_name", "middle_name", "birth_date", "group_id") VALUES (4, 'Сидоров', 'Алексей', 'Сергеевич', '2005-11-05', 1);
INSERT INTO students ("student_id", "last_name", "first_name", "middle_name", "birth_date", "group_id") VALUES (5, 'Смирнов', 'Влад', 'Сергеевич', '2007-01-02', 3);
SELECT setval(pg_get_serial_sequence('students', 'student_id'), COALESCE((SELECT MAX(student_id) FROM students), 1), (SELECT COUNT(*) > 0 FROM students));

-- teachers: 3
INSERT INTO teachers ("teacher_id", "full_name", "position") VALUES (1, 'Ежова Анна Владимировна', 'Преподаватель');
INSERT INTO teachers ("teacher_id", "full_name", "position") VALUES (2, 'Сафин Ильнар Ринатович', 'Преподаватель');
INSERT INTO teachers ("teacher_id", "full_name", "position") VALUES (3, 'Хабибуллина Гульнара Мухаматовна', 'Старший мастер');
SELECT setval(pg_get_serial_sequence('teachers', 'teacher_id'), COALESCE((SELECT MAX(teacher_id) FROM teachers), 1), (SELECT COUNT(*) > 0 FROM teachers));

-- disciplines: 3
INSERT INTO disciplines ("discipline_id", "name", "hours") VALUES (1, 'Программирование', 144);
INSERT INTO disciplines ("discipline_id", "name", "hours") VALUES (2, 'Базы данных', 108);
INSERT INTO disciplines ("discipline_id", "name", "hours") VALUES (3, 'Английский язык', 72);
SELECT setval(pg_get_serial_sequence('disciplines', 'discipline_id'), COALESCE((SELECT MAX(discipline_id) FROM disciplines), 1), (SELECT COUNT(*) > 0 FROM disciplines));

-- assignments: 4
INSERT INTO assignments ("assignment_id", "group_id", "discipline_id", "teacher_id", "semester") VALUES (1, 1, 1, 1, 1);
INSERT INTO assignments ("assignment_id", "group_id", "discipline_id", "teacher_id", "semester") VALUES (2, 1, 2, 2, 1);
INSERT INTO assignments ("assignment_id", "group_id", "discipline_id", "teacher_id", "semester") VALUES (3, 2, 1, 1, 1);
INSERT INTO assignments ("assignment_id", "group_id", "discipline_id", "teacher_id", "semester") VALUES (4, 3, 3, 3, 1);
SELECT setval(pg_get_serial_sequence('assignments', 'assignment_id'), COALESCE((SELECT MAX(assignment_id) FROM assignments), 1), (SELECT COUNT(*) > 0 FROM assignments));

-- grades: 6
INSERT INTO grades ("grade_id", "student_id", "assignment_id", "grade_date", "value", "control_type") VALUES (1, 1, 1, '2026-11-25', 5, 'Текущий');
INSERT INTO grades ("grade_id", "student_id", "assignment_id", "grade_date", "value", "control_type") VALUES (2, 1, 1, '2026-12-02', 4, 'Текущий');
INSERT INTO grades ("grade_id", "student_id", "assignment_id", "grade_date", "value", "control_type") VALUES (3, 1, 1, '2026-12-10', 5, 'Рубежный');
INSERT INTO grades ("grade_id", "student_id", "assignment_id", "grade_date", "value", "control_type") VALUES (4, 2, 1, '2026-11-25', 3, 'Текущий');
INSERT INTO grades ("grade_id", "student_id", "assignment_id", "grade_date", "value", "control_type") VALUES (5, 2, 1, '2026-12-05', 2, 'Текущий');
INSERT INTO grades ("grade_id", "student_id", "assignment_id", "grade_date", "value", "control_type") VALUES (6, 5, 4, '2026-12-19', 5, 'Текущий');
SELECT setval(pg_get_serial_sequence('grades', 'grade_id'), COALESCE((SELECT MAX(grade_id) FROM grades), 1), (SELECT COUNT(*) > 0 FROM grades));

-- absences: 2
INSERT INTO absences ("absence_id", "student_id", "assignment_id", "absence_date", "hours", "is_excused") VALUES (1, 2, 1, '2026-12-01', 2, FALSE);
INSERT INTO absences ("absence_id", "student_id", "assignment_id", "absence_date", "hours", "is_excused") VALUES (2, 2, 1, '2026-12-08', 4, TRUE);
SELECT setval(pg_get_serial_sequence('absences', 'absence_id'), COALESCE((SELECT MAX(absence_id) FROM absences), 1), (SELECT COUNT(*) > 0 FROM absences));

-- users: 7
INSERT INTO users ("user_id", "login", "password_hash", "salt", "role", "teacher_id", "student_id") VALUES (26, 'admin', '65dec46c2b8527fdd9590d001c0a82eeddf651c5f310e31c083978ed6dce5c73', '981e4441e580ef9e', 'admin', NULL, NULL);
INSERT INTO users ("user_id", "login", "password_hash", "salt", "role", "teacher_id", "student_id") VALUES (27, 'teacher1', '772ae5828b41c182558e0d8ea9c74fb334d5ae7e94555dd0c968ff353799f13d', 'a5b2273c85adc14d', 'teacher', 1, NULL);
INSERT INTO users ("user_id", "login", "password_hash", "salt", "role", "teacher_id", "student_id") VALUES (28, 'teacher2', '53248f09ab0e214b495b1070754c986c509cceeda1919da24920888bb0dfda19', '9f42ac2690fd7991', 'teacher', 2, NULL);
INSERT INTO users ("user_id", "login", "password_hash", "salt", "role", "teacher_id", "student_id") VALUES (29, 'student1', 'a53027fdd57f321c3f1df354d6b28914eace8283c211399ed7963e48ae83483c', 'c91f25eea93d8c51', 'student', NULL, 1);
INSERT INTO users ("user_id", "login", "password_hash", "salt", "role", "teacher_id", "student_id") VALUES (30, 'student2', '66c1df26be02158b716bb2dfc0a7902a2bc4ed38974eb33f349249198cf10a4b', '0de5c7a747999866', 'student', NULL, 2);
INSERT INTO users ("user_id", "login", "password_hash", "salt", "role", "teacher_id", "student_id") VALUES (31, 'student3', 'def5166741b7292fbaeb2e0d67e892d4179fd64fc9d7ea24a0f66126a53119b4', '48a420e72c021b50', 'student', NULL, 3);
INSERT INTO users ("user_id", "login", "password_hash", "salt", "role", "teacher_id", "student_id") VALUES (32, 'vlad', 'cfd336adaf278dcf9aaa6aa9bab44a9f54dffe08057fe27671456bb0c37e57eb', '90708d96d5fd77e3', 'student', NULL, 5);
SELECT setval(pg_get_serial_sequence('users', 'user_id'), COALESCE((SELECT MAX(user_id) FROM users), 1), (SELECT COUNT(*) > 0 FROM users));

COMMIT;
