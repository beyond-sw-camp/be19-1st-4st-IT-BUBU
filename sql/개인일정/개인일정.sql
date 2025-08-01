-- 개인일정, 타임라인



-- 개인일정 생성

INSERT
  INTO schedule
VALUES
( 
  NULL
, '송년회'
, '원례 회의 진행'
, null
, null
, 1                                   -- user_no
  );



-- 개인일정 조회
-- procedure = check_schedule

DELIMITER //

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
END //

DELIMITER ;

CALL check_schedule('김민지', '');


-- 개인일정 수정
-- AUTO_INCREMENT를 사용할 경우 REPLACE가 더 적합
-- 행을 치환하는 작업이기 때문에


REPLACE                    
   INTO schedule            
VALUES
( 
  22                       
, '반갑습니다'
, '일정을 추가합니다'
, null
, null
, 1
  );


-- 개인일정 삭제(del_schedule)        

DROP PROCEDURE IF EXISTS del_schedule;
delimiter //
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
END//

delimiter ; 


CALL del_schedule('1', '반갑습니다', '일정을 추가합니다');       -- 1. user_no, 2. schedule_title, 3. schedule_contents(추가)
                                                                 -- 이렇게 안하면 한 유저에 대한 같은 이름 스케쥴 제목들이 다 사라짐
