CREATE DATABASE UniversityCourseSystem;
GO

USE UniversityCourseSystem;
GO

CREATE TABLE Students
(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(50) NOT NULL,
    Surname NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) NOT NULL UNIQUE,
    BirthDate DATETIME NOT NULL
);
GO

CREATE TABLE Courses
(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    Credit INT NOT NULL,
    Price DECIMAL(10,2) NOT NULL
);
GO

CREATE TABLE Enrollments
(
    Id INT IDENTITY(1,1) PRIMARY KEY,
    StudentId INT NOT NULL,
    CourseId INT NOT NULL,
    EnrollmentDate DATETIME NOT NULL,

    CONSTRAINT FK_Enrollments_Students
        FOREIGN KEY (StudentId) REFERENCES Students(Id),

    CONSTRAINT FK_Enrollments_Courses
        FOREIGN KEY (CourseId) REFERENCES Courses(Id)
);
GO

INSERT INTO Students (Name, Surname, Email, BirthDate)
VALUES
('Ali', 'Mammadov', 'ali@gmail.com', '2002-05-12'),
('Aysel', 'Aliyeva', 'aysel@gmail.com', '2001-08-20'),
('Murad', 'Hasanov', 'murad@gmail.com', '2003-01-15'),
('Fatima', 'Ibadzada', 'fatima@gmail.com', '2002-11-10'),
('Leyla', 'Karimova', 'leyla@gmail.com', '2001-03-25'),
('Orkhan', 'Rahimov', 'orkhan@gmail.com', '2003-07-18');
GO

INSERT INTO Courses (Name, Credit, Price)
VALUES
('C# Programming', 6, 250),
('SQL Database', 5, 200),
('HTML CSS', 3, 150),
('JavaScript', 4, 220),
('Python', 6, 300),
('Computer Networks', 2, 180);
GO

INSERT INTO Enrollments (StudentId, CourseId, EnrollmentDate)
VALUES
(1, 1, DATEADD(DAY, -2, GETDATE())),
(1, 2, DATEADD(DAY, -10, GETDATE())),
(1, 4, DATEADD(DAY, -20, GETDATE())),

(2, 1, DATEADD(DAY, -3, GETDATE())),
(2, 3, DATEADD(DAY, -15, GETDATE())),

(3, 2, DATEADD(DAY, -5, GETDATE())),

(4, 1, DATEADD(DAY, -1, GETDATE())),
(4, 2, DATEADD(DAY, -7, GETDATE())),
(4, 4, DATEADD(DAY, -12, GETDATE())),
(4, 5, DATEADD(DAY, -25, GETDATE())),

(5, 3, DATEADD(DAY, -40, GETDATE())),

(6, 5, DATEADD(DAY, -4, GETDATE()));
GO

SELECT
    s.Id,
    s.Name,
    s.Surname,
    COUNT(e.Id) AS CourseCount
FROM Students s
LEFT JOIN Enrollments e
    ON s.Id = e.StudentId
GROUP BY
    s.Id,
    s.Name,
    s.Surname;

	SELECT
    c.Id,
    c.Name AS Course,
    COUNT(e.Id) AS StudentCount
FROM Courses c
LEFT JOIN Enrollments e
    ON c.Id = e.CourseId
GROUP BY
    c.Id,
    c.Name;

	SELECT
    e.Id,
    s.Name + ' ' + s.Surname AS Student,
    c.Name AS Course,
    e.EnrollmentDate
FROM Enrollments e
INNER JOIN Students s
    ON e.StudentId = s.Id
INNER JOIN Courses c
    ON e.CourseId = c.Id;

	SELECT *
FROM Courses
WHERE Credit >= 3;

SELECT
    c.Name AS Course,
    COUNT(e.Id) AS StudentCount,
    COUNT(e.Id) * c.Price AS TotalIncome
FROM Courses c
LEFT JOIN Enrollments e
    ON c.Id = e.CourseId
GROUP BY
    c.Id,
    c.Name,
    c.Price;

	SELECT TOP 1
    s.Id,
    s.Name,
    s.Surname,
    COUNT(e.Id) AS CourseCount
FROM Students s
JOIN Enrollments e
    ON s.Id = e.StudentId
GROUP BY
    s.Id,
    s.Name,
    s.Surname
ORDER BY COUNT(e.Id) DESC;

SELECT
    s.Id,
    s.Name,
    s.Surname
FROM Students s
LEFT JOIN Enrollments e
    ON s.Id = e.StudentId
WHERE e.Id IS NULL;

SELECT
    e.Id,
    s.Name,
    s.Surname,
    c.Name AS Course,
    e.EnrollmentDate
FROM Enrollments e
JOIN Students s
    ON e.StudentId = s.Id
JOIN Courses c
    ON e.CourseId = c.Id
WHERE e.EnrollmentDate >= DATEADD(DAY, -7, GETDATE());

SELECT
    e.Id,
    s.Name,
    s.Surname,
    c.Name AS Course,
    e.EnrollmentDate
FROM Enrollments e
JOIN Students s
    ON e.StudentId = s.Id
JOIN Courses c
    ON e.CourseId = c.Id
WHERE e.EnrollmentDate >= DATEADD(DAY, -30, GETDATE());

SELECT
    c.Name AS [Course Name],
    MIN(e.EnrollmentDate) AS [First Enrollment Date],
    MAX(e.EnrollmentDate) AS [Last Enrollment Date]
FROM Courses c
LEFT JOIN Enrollments e
    ON c.Id = e.CourseId
GROUP BY
    c.Id,
    c.Name;

	SELECT
    s.Id,
    s.Name,
    s.Surname,
    MIN(e.EnrollmentDate) AS FirstEnrollment,
    MAX(e.EnrollmentDate) AS LastEnrollment,
    DATEDIFF(
        DAY,
        MIN(e.EnrollmentDate),
        MAX(e.EnrollmentDate)
    ) AS DaysBetween
FROM Students s
JOIN Enrollments e
    ON s.Id = e.StudentId
GROUP BY
    s.Id,
    s.Name,
    s.Surname;

	SELECT *
FROM Courses
WHERE Price > (
    SELECT AVG(Price)
    FROM Courses
);

SELECT
    s.Id,
    s.Name,
    s.Surname,
    COUNT(e.Id) AS CourseCount
FROM Students s
JOIN Enrollments e
    ON s.Id = e.StudentId
GROUP BY
    s.Id,
    s.Name,
    s.Surname
HAVING COUNT(e.Id) >= 3;

SELECT
    c.Name AS Course,
    COUNT(e.Id) AS StudentCount
FROM Courses c
JOIN Enrollments e
    ON c.Id = e.CourseId
GROUP BY
    c.Id,
    c.Name;

WITH LastEnrollments AS
(
    SELECT
        e.Id,
        e.StudentId,
        e.CourseId,
        e.EnrollmentDate,
        ROW_NUMBER() OVER
        (
            PARTITION BY e.StudentId
            ORDER BY e.EnrollmentDate DESC
        ) AS RowNum
    FROM Enrollments e
)
SELECT
    s.Name,
    s.Surname,
    c.Name AS Course,
    le.EnrollmentDate
FROM LastEnrollments le
JOIN Students s
    ON le.StudentId = s.Id
JOIN Courses c
    ON le.CourseId = c.Id
WHERE le.RowNum = 1;