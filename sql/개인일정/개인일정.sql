-- 개인일정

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
  NULL                                     -- schedule_no
, '송년회'                                 -- 일정 이름
, '원례 회의 진행'                         -- 일저 내용
, NULL                                     -- start,enddate 는 null 값 가능             
, NULL 
, 1                                        -- user_no                                
  );
  
  
-- 개인일정 조회
-- procedure = check_schedule
CREATE OR REPLACE PROCEDURE check_schedule (               
    IN check_schedule_user_name VARCHAR(5),
    IN check_schedule_title VARCHAR(255)
)
BEGIN
    SELECT
        ROW_NUMBER() OVER (ORDER BY b.schedule_startdate) AS '순번'       
     ,  b.schedule_no AS '일정번호' 
     ,  b.schedule_title AS '개인 일정 이름'
     ,  b.schedule_contents AS '일정내용'
     ,  b.schedule_startdate AS '시작날짜'
     ,  b.schedule_enddate AS '종료날짜'
    FROM user a
    JOIN schedule b ON a.user_no = b.user_no
    WHERE a.user_name = check_schedule_user_name
      and b.schedule_title LIKE CONCAT('%', check_schedule_title, '%')
	 ORDER BY b.schedule_no DESC;
END ;

CALL check_schedule('김민지', '');

 
-- 개인일정 수정

SELECT * FROM schedule	;

REPLACE                    
   INTO schedule            
VALUES
( 
  26                      
, '송년회'
, '주말 등산 모임'
, '0000-00-00 00:00:00'
, '0000-00-00 00:00:00'
, 1
  );

SELECT * FROM schedule	;

-- 개인일정 삭제(del_schedule)
  
DROP PROCEDURE IF EXISTS del_schedule;
CREATE OR REPLACE PROCEDURE del_schedule(
    IN del_schedule_user_no VARCHAR(255),
    IN del_schedule_title VARCHAR(255),
    IN del_schedule_contents VARCHAR(255)
     )
 BEGIN
DELETE a
  FROM schedule a
  JOIN user b ON a.user_no = b.user_no 
 WHERE del_schedule_user_no = b.user_no
   AND del_schedule_title = a.schedule_title 
   AND del_schedule_contents = a.schedule_contents;
END;

CALL del_schedule('1', '송년회', '주말 등산 모임');

SELECT * FROM schedule	;


