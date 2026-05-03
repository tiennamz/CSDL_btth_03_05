CREATE DATABASE bt_03_05;
USE bt_03_05;


CREATE TABLE Student (
    student_id VARCHAR(10) PRIMARY KEY,
    student_name NVARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL
);


CREATE TABLE Course (
    course_id VARCHAR(10) PRIMARY KEY,
    course_name NVARCHAR(100) NOT NULL
);


CREATE TABLE Enrollment (
    student_id VARCHAR(10),
    course_id VARCHAR(10),
    score FLOAT,
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id),
    FOREIGN KEY (course_id) REFERENCES Course(course_id)
);


INSERT INTO Student (student_id, student_name, date_of_birth) VALUES
('SV001', N'Nguyễn Văn A', '2003-05-10'), 
('SV002', N'Trần Thị B', '2004-01-15'), 
('SV003', N'Lê Văn C', '2002-11-20'), 
('SV004', N'Phạm Thị D', '2003-08-25'), 
('SV005', N'Đỗ Tiến E', '2005-02-28');

INSERT INTO Course (course_id, course_name) VALUES
('KH01', N'Tiếng Anh Giao Tiếp'),
('KH02', N'Triết học'),
('KH03', N'Cơ sở dữ liệu');

INSERT INTO Enrollment (student_id, course_id, score) VALUES
('SV001', 'KH01', 8.0),
('SV002', 'KH01', 9.5), 
('SV003', 'KH01', 9.5), 
('SV001', 'KH02', 7.0), 
('SV005', 'KH02', 8.5), 
('SV002', 'KH03', 9.0);

-- 1.	Tìm những sinh viên có độ tuổi trẻ hơn sinh viên có mã "SV001". 


SELECT
student_name,
YEAR(date_of_birth) AS year_of_birth
FROM student
WHERE YEAR(date_of_birth) < (
	-- tìm tuổi 
	SELECT YEAR(date_of_birth)
	FROM student
	WHERE student_id = 'SV001'
);


-- 2.	Phòng học vụ cần trao học bổng. Hãy tìm ra thông tin (Tên, Mã SV, Điểm) của thủ khoa môn "Tiếng Anh Giao Tiếp". (Lưu ý: Nếu nhiều sinh viên cùng điểm cao nhất thì phải hiện tất cả).
-- tìm tên sv
SELECT student_name
FROM student
WHERE student_id IN (
-- tìm id sv
	SELECT student_id
	FROM enrollment
	WHERE score = (
		-- tìm điểm max
		SELECT MAX(score)
		FROM enrollment
		WHERE course_id = (
			-- tìm id môn "Tiếng Anh Giao Tiếp"													
			SELECT course_id
			FROM course
			WHERE course_name = 'Tiếng Anh Giao Tiếp'
		)
	)
);

-- 3.	Tìm những Sinh viên chưa đăng ký bất kỳ khóa học nào.


SELECT student_name
FROM student
WHERE student_id NOT IN (
	SELECT student_id
	FROM enrollment
);

-- 4.	Nhà trường quyết định hủy khóa học "Triết học". Tuy nhiên, nếu dùng lệnh DELETE xóa khóa học này ngay lập tức,
-- MySQL sẽ báo lỗi vì đang có sinh viên đăng ký môn này. Viết 2 câu lệnh DELETE theo đúng thứ tự để xóa hoàn toàn khóa
-- học này khỏi hệ thống mà không bị lỗi. 
SHOW CREATE TABLE Enrollment;

ALTER TABLE Enrollment
DROP CONSTRAINT enrollment_ibfk_1,
DROP CONSTRAINT enrollment_ibfk_2,
ADD FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
ADD FOREIGN KEY (course_id) REFERENCES Course(course_id) ON DELETE CASCADE;


DELETE FROM Course
WHERE course_name = 'Triết học';
