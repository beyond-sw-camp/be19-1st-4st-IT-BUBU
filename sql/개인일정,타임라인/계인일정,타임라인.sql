-- 개인일정, 타임라인

-- DROP TABLE IF EXISTS Schedule CASCADE;
-- CREATE TABLE IF NOT EXISTS Schedule  (
-- 	 schedule_no 	INT	NOT NULL  AUTO_INCREMENT,
-- 	 schedule_title 	varchar(255)	NOT NULL,
-- 	 schedule_contents 	TEXT	NOT NULL,
-- 	 schedule_startdate 	DATETIME	NULL,
-- 	 schedule_enddate 	DATETIME	NULL,
-- 	 user_no 	INT	NOT NULL,
-- 	 CONSTRAINT  PK_SCHEDULE  PRIMARY KEY (schedule_no),
-- 	 CONSTRAINT FK_Schedule_User FOREIGN KEY (user_no) REFERENCES user(user_no)
-- ) ENGINE=INNODB COMMENT '개인일정';

-- ----------------------------------------------------

-- 개인일정 생성

INSERT
  INTO schedule
VALUES
( 
  NULL
, '안녕하세요'
, '일정내용'
, '0000-00-00 00:00:00'
, '0000-00-00 00:00:00'
, 1
  );
  
  
-- 개인일정 조회
-- procedure = check_schedule
delimiter //  
CREATE OR REPLACE PROCEDURE check_schedule(
    IN check_schedule_user_name VARCHAR(3)
     )
 BEGIN
SELECT
       b.schedule_no AS '일정번호'
     , b.schedule_title AS '개인 일정 이름'
     , b.schedule_contents AS '일정내용'
     , b.schedule_startdate AS '시작날짜'
     , b.schedule_enddate AS '종료날짜'
  FROM user a
  JOIN schedule b ON a.user_no = b.user_no 
 WHERE check_schedule_user_name = user_name;	
END//

delimiter ;  

CALL check_schedule('김민지');
 
-- 개인일정 수정

REPLACE
   INTO schedule
VALUES
( 
  22                       
, '반갑습니다.'
, '일정을 추가합니다.'
, '1111-11-11 11:11:11'
, '2222-11-11 11:11:11'
, 1
  );


-- 개인일정 삭제(del_schedule)
  
delimiter //
CREATE OR REPLACE PROCEDURE del_schedule(
    IN del_schedule_no int
     )
 BEGIN
DELETE
  FROM schedule
 WHERE del_schedule_no = schedule_no;
 
END//

delimiter ;  

CALL del_schedule('22');


-- 타임라인 조회(check_timeline)

 delimiter //  
CREATE OR REPLACE PROCEDURE check_timeline(
    IN check_timeline_user_name VARCHAR(3)
     )
 BEGIN
SELECT
       c.time_id AS '타임라인 ID'
     , c.time_title AS '타임라인 제목'
     , c.time_contents AS '타임라인 내용'
     , c.time_date AS '타임라인 작성일자'
  FROM user a
  JOIN schedule b ON a.user_no = b.user_no 
  JOIN timeline c ON b.schedule_no = c.schedule_no
 WHERE check_timeline_user_name = user_name;
END//

delimiter ;  

CALL check_timeline('김민지');