/*
 * DATABASE SETUP - SESSION 15 EXAM
 * Database: StudentManagement
 */

DROP DATABASE IF EXISTS StudentManagement;
CREATE DATABASE StudentManagement;
USE StudentManagement;

-- =============================================
-- 1. TABLE STRUCTURE
-- =============================================

-- Table: Students
CREATE TABLE Students (
    StudentID CHAR(5) PRIMARY KEY,
    FullName VARCHAR(50) NOT NULL,
    TotalDebt DECIMAL(10,2) DEFAULT 0
);

-- Table: Subjects
CREATE TABLE Subjects (
    SubjectID CHAR(5) PRIMARY KEY,
    SubjectName VARCHAR(50) NOT NULL,
    Credits INT CHECK (Credits > 0)
);

-- Table: Grades
CREATE TABLE Grades (
    StudentID CHAR(5),
    SubjectID CHAR(5),
    Score DECIMAL(4,2) CHECK (Score BETWEEN 0 AND 10),
    PRIMARY KEY (StudentID, SubjectID),
    CONSTRAINT FK_Grades_Students FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    CONSTRAINT FK_Grades_Subjects FOREIGN KEY (SubjectID) REFERENCES Subjects(SubjectID)
);

-- Table: GradeLog
CREATE TABLE GradeLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    StudentID CHAR(5),
    OldScore DECIMAL(4,2),
    NewScore DECIMAL(4,2),
    ChangeDate DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- 2. SEED DATA
-- =============================================

-- Insert Students
INSERT INTO Students (StudentID, FullName, TotalDebt) VALUES 
('SV01', 'Ho Khanh Linh', 5000000),
('SV03', 'Tran Thi Khanh Huyen', 0);

-- Insert Subjects
INSERT INTO Subjects (SubjectID, SubjectName, Credits) VALUES 
('SB01', 'Co so du lieu', 3),
('SB02', 'Lap trinh Java', 4),
('SB03', 'Lap trinh C', 3);

-- Insert Grades
INSERT INTO Grades (StudentID, SubjectID, Score) VALUES 
('SV01', 'SB01', 8.5), -- Passed
('SV03', 'SB02', 3.0); -- Failed

-- End of File

-- PHẦN A – CƠ BẢN (4 điểm)

-- Câu 1 (Trigger - 2đ)
delimiter //
create trigger tg_CheckScore
before insert on grades
for each row
begin 
	if new.score < 0 then
		set new.Score = 0;
	elseif new.Score > 10 then
		set new.Score= 10;
	end if;
end
// delimiter ;

insert into grades values ('sv03','sb01',15);
insert into grades values ('sv03','sb03',-5);

select * from grades where studentid='sv03';

-- Câu 2 (Transaction - 2đ):
start transaction;
insert into students(StudentID, FullName) values
('SV02', 'Ha Bich Ngoc');

update students 
set TotalDebt =	5000000
where StudentID = 'SV02';
commit;

select * from students where studentid='sv02';

-- PHẦN B – KHÁ (3 điểm)

-- Câu 3 (Trigger - 1.5đ):

delimiter //
create trigger tg_LogGradeUpdate 
after update on grades
for each row 
begin 
	if old.Score <> new.Score then
		insert into GradeLog (StudentID, OldScore, NewScore, ChangeDate) values
        (old.StudentID,old.score,new.score,now());
	end if;
end
// delimiter ;

update grades
set score = 2.5
where studentid='sv03' and subjectid='sb02';

select * from gradelog;

-- Câu 4 (Transaction & Procedure cơ bản - 1.5đ):

delimiter //
create procedure sp_PayTuition()
begin
	declare v_totalDebt int;

	start transaction;
    
    update Students 
    set TotalDebt = TotalDebt - 2000000
    where StudentID = 'SV01';
    
    select TotalDebt into v_totalDebt
	from Students
    where StudentID = 'SV01';
    
	if v_totalDebt < 0 then 
		rollback;
	else 
		commit;
	end if;
end
// delimiter ;

select totaldebt from students where studentid='sv01';

call sp_paytuition();

select totaldebt from students where studentid='sv01';

-- PHẦN C – GIỎI (3 điểm)

-- Câu 5 (Trigger nâng cao - 1.5đ): 

delimiter //
create trigger tg_PreventPassUpdate
before update on Grades
for each row
begin
	if old.score >= 4.0 then 
		SIGNAL SQLSTATE '45000' set message_text = 'không được phép sửa điểm nữa để đảm bảo tính minh bạch (score >= 4.0).';
	end if;
end
// delimiter ;

update grades
set score = 9
where studentid='sv01' and subjectid='sb01';

-- Câu 6 (Stored Procedure & Transaction - 1.5đ):
delimiter //
create procedure sp_DeleteStudentGrade (p_StudentID varchar(100), p_SubjectID varchar(100))
begin
	declare v_oldScore float;
	start transaction;
    
	select score into v_oldScore
    from Grade 
    where studentID = p_StudentID and SubjectID = p_SubjectID;
    
	insert into GradeLog (StudentID, OldScore, NewScore, ChangeDate) values
        (p_StudentID,v_oldScore,null,now());
        
	delete from Grades
	where studentID = p_StudentID and SubjectID = p_SubjectID;
 
	if ROW_COUNT() = 0 then
		rollback;
	else 
		commit;
	end if;
	
end
// delimiter ; 

select * from grades where studentid='sv03' and subjectid='sb02';

call sp_deletestudentgrade('sv03','sb02');

select * from grades where studentid='sv03' and subjectid='sb02';

select * from gradelog;
