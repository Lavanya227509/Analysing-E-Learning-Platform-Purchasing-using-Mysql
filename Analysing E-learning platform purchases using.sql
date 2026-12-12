CREATE DATABASE Learner_Database;
USE Learner_Database;
CREATE TABLE Learners (
    learner_id INT PRIMARY KEY,
    learner_name VARCHAR(100) NOT NULL,
    country VARCHAR(50)
);
CREATE TABLE Courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2)
);
CREATE TABLE Purchases (
    purchase_id INT PRIMARY KEY,
    learner_id INT,
    course_id INT,
    quantity INT,
    purchase_date DATE,

    FOREIGN KEY (learner_id)
    REFERENCES Learners(learner_id),

    FOREIGN KEY (course_id)
    REFERENCES Courses(course_id)
);
INSERT INTO Learners VALUES
(1, 'Arun', 'India'),
(2, 'Priya', 'India'),
(3, 'John', 'USA'),
(4, 'Divya', 'UK'),
(5, 'Kumar', 'India');
INSERT INTO Courses VALUES
(101, 'SQL Basics', 'Beginner', 3000),
(102, 'Python', 'Beginner', 5000),
(103, 'Power BI', 'Intermediate', 7000),
(104, 'Data Analytics', 'Advanced', 12000),
(105, 'Excel', 'Intermediate', 4000);
INSERT INTO Purchases VALUES
(1, 1, 101, 2, '2026-01-10'),
(2, 1, 103, 1, '2026-01-15'),
(3, 2, 102, 2, '2026-02-01'),
(4, 2, 104, 1, '2026-02-10'),
(5, 3, 103, 2, '2026-02-15'),
(6, 3, 105, 1, '2026-03-01'),
(7, 4, 104, 2, '2026-03-05'),
(8, 5, 101, 1, '2026-03-10');
SELECT * FROM Learners;
SELECT * FROM Courses;
SELECT * FROM Purchases;
SELECT
    l.learner_name,
    c.course_name,
    c.category,
    p.quantity,
    c.price,
    (c.price * p.quantity) AS Total_Amount,
    p.purchase_date
FROM Purchases p
INNER JOIN Learners l
    ON p.learner_id = l.learner_id
INNER JOIN Courses c
    ON p.course_id = c.course_id;
    SELECT
    l.learner_name,
    c.course_name,
    p.quantity,
    c.price
FROM Learners l
LEFT JOIN Purchases p
    ON l.learner_id = p.learner_id
LEFT JOIN Courses c
    ON p.course_id = c.course_id;
    SELECT
    c.course_name,
    c.category,
    p.quantity,
    p.purchase_date
FROM Purchases p
RIGHT JOIN Courses c
    ON p.course_id = c.course_id;
    SELECT
    l.learner_name AS Learner_Name,
    l.country AS Country,
    SUM(c.price * p.quantity) AS Total_Spending
FROM Learners l
INNER JOIN Purchases p
    ON l.learner_id = p.learner_id
INNER JOIN Courses c
    ON p.course_id = c.course_id
GROUP BY
    l.learner_id,
    l.learner_name,
    l.country
ORDER BY Total_Spending DESC;
SELECT
    c.course_name AS Course_Name,
    SUM(p.quantity) AS Total_Quantity
FROM Courses c
INNER JOIN Purchases p
    ON c.course_id = p.course_id
GROUP BY
    c.course_id,
    c.course_name
ORDER BY Total_Quantity DESC
LIMIT 3;
SELECT
    c.category AS Category,
    SUM(c.price * p.quantity) AS Total_Revenue,
    COUNT(DISTINCT p.learner_id) AS Unique_Learners
FROM Courses c
INNER JOIN Purchases p
    ON c.course_id = p.course_id
GROUP BY c.category
ORDER BY Total_Revenue DESC;
SELECT
    l.learner_id,
    l.learner_name,
    COUNT(DISTINCT c.category) AS Total_Categories
FROM Learners l
INNER JOIN Purchases p
    ON l.learner_id = p.learner_id
INNER JOIN Courses c
    ON p.course_id = c.course_id
GROUP BY
    l.learner_id,
    l.learner_name
HAVING COUNT(DISTINCT c.category) > 1;
SELECT
    c.course_id,
    c.course_name,
    c.category,
    c.price
FROM Courses c
LEFT JOIN Purchases p
    ON c.course_id = p.course_id
WHERE p.purchase_id IS NULL;
SELECT
    l.learner_id,
    l.learner_name,
    SUM(c.price * p.quantity) AS Total_Spending
FROM Learners l
INNER JOIN Purchases p
    ON l.learner_id = p.learner_id
INNER JOIN Courses c
    ON p.course_id = c.course_id
GROUP BY
    l.learner_id,
    l.learner_name
HAVING SUM(c.price * p.quantity) >
(
    SELECT AVG(Learner_Total)
    FROM
    (
        SELECT
            SUM(c2.price * p2.quantity) AS Learner_Total
        FROM Learners l2
        INNER JOIN Purchases p2
            ON l2.learner_id = p2.learner_id
        INNER JOIN Courses c2
            ON p2.course_id = c2.course_id
        GROUP BY l2.learner_id
    ) AS Average_Spending
);
SELECT
    course_id,
    course_name,
    category,
    price
FROM Courses
WHERE price > ANY
(
    SELECT price
    FROM Courses
    WHERE category = 'Beginner'
)
ORDER BY price DESC;
SELECT
    l.learner_id,
    l.learner_name,
    l.country,
    t.total_spending
FROM Learners l
INNER JOIN
(
    SELECT
        p.learner_id,
        SUM(c.price * p.quantity) AS total_spending
    FROM Purchases p
    INNER JOIN Courses c
        ON p.course_id = c.course_id
    GROUP BY p.learner_id
) t
    ON l.learner_id = t.learner_id
WHERE t.total_spending >
(
    SELECT AVG(country_data.total_spending)
    FROM
    (
        SELECT
            l2.learner_id,
            l2.country,
            SUM(c2.price * p2.quantity) AS total_spending
        FROM Learners l2
        INNER JOIN Purchases p2
            ON l2.learner_id = p2.learner_id
        INNER JOIN Courses c2
            ON p2.course_id = c2.course_id
        GROUP BY l2.learner_id, l2.country
    ) country_data
    WHERE country_data.country = l.country
);
WITH Learner_Spending AS
(
    SELECT
        l.learner_id,
        l.learner_name,
        SUM(c.price * p.quantity) AS Total_Spending
    FROM Learners l
    INNER JOIN Purchases p
        ON l.learner_id = p.learner_id
    INNER JOIN Courses c
        ON p.course_id = c.course_id
    GROUP BY
        l.learner_id,
        l.learner_name
)

SELECT
    learner_id,
    learner_name,
    Total_Spending
FROM Learner_Spending
WHERE Total_Spending > 10000
ORDER BY Total_Spending DESC;
SELECT
    l.learner_id,
    l.learner_name,
    SUM(c.price * p.quantity) AS Total_Spending,

    CASE
        WHEN SUM(c.price * p.quantity) > 15000
            THEN 'High Value'

        WHEN SUM(c.price * p.quantity) BETWEEN 8000 AND 15000
            THEN 'Medium Value'

        WHEN SUM(c.price * p.quantity) < 8000
            THEN 'Low Value'
    END AS Spending_Category

FROM Learners l

INNER JOIN Purchases p
    ON l.learner_id = p.learner_id

INNER JOIN Courses c
    ON p.course_id = c.course_id

GROUP BY
    l.learner_id,
    l.learner_name

ORDER BY Total_Spending DESC;
SELECT
    c.course_id,
    c.course_name,
    IFNULL(COUNT(p.purchase_id), 0) AS purchase_count
FROM Courses c
LEFT JOIN Purchases p
    ON c.course_id = p.course_id
GROUP BY
    c.course_id,
    c.course_name
ORDER BY purchase_count DESC;
CREATE VIEW category_performance_view AS
SELECT
    c.category AS Category,
    SUM(c.price * p.quantity) AS Total_Revenue,
    COUNT(p.purchase_id) AS Number_of_Purchases,
    COALESCE(
        SUM(c.price * p.quantity) /
        NULLIF(COUNT(p.purchase_id), 0),
        0
    ) AS Average_Revenue_Per_Purchase
FROM Courses c
LEFT JOIN Purchases p
    ON c.course_id = p.course_id
GROUP BY c.category;
SELECT * FROM category_performance_view;
