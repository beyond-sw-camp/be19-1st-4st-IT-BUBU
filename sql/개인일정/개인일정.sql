/* 구분자를 ";" 으(로) 변경 */
/* 127.0.0.1 에 MariaDB or MySQL (TCP/IP) 을(를) 통해 연결 중, 사용자 이름 "root", 암호 사용: No… */
/* Access denied for user 'root'@'localhost' (using password: NO) */
/* 127.0.0.1 에 MariaDB or MySQL (TCP/IP) 을(를) 통해 연결 중, 사용자 이름 "root", 암호 사용: Yes… */
SELECT CONNECTION_ID();
SHOW VARIABLES;
/* 문자 집합: utf8mb4 */
SHOW /*!50002 GLOBAL */ STATUS;
SELECT NOW();
/* 연결됨. 스레드-ID: 32 */
/* Reading function definitions from C:\Program Files (x86)\Common Files\MariaDBShared\HeidiSQL\functions-mariadb.ini */
SHOW TABLES FROM `information_schema`;
SHOW DATABASES;
/* "root" 세션 시작 */
/* "C:\lecture\01_db\06_join.sql" (3.6 KiB) 파일을 쿼리 탭 #1 으로 불러오는 중… */
/* "C:\Users\SHS\Desktop\4_4st_IT_clonefile\sql\DDL\1st_PROJECT_ver.1.2.sql" (33.3 KiB) 파일을 쿼리 탭 #2 으로 불러오는 중… */
/* "C:\Users\SHS\AppData\Roaming\HeidiSQL\Backups\query-tab-2025-08-01_09-09-09-405.sql" (2.1 KiB) 파일을 쿼리 탭 #3 으로 불러오는 중… */
/* 화면 DPI에 대한 크기조정 제어: 125% */
/* 127.0.0.1 에 MariaDB or MySQL (TCP/IP) 을(를) 통해 연결 중, 사용자 이름 "bucket2", 암호 사용: Yes… */
SELECT CONNECTION_ID();
SHOW VARIABLES;
/* 문자 집합: utf8mb4 */
SHOW /*!50002 GLOBAL */ STATUS;
SELECT NOW();
/* 연결됨. 스레드-ID: 33 */
/* Reading function definitions from C:\Program Files (x86)\Common Files\MariaDBShared\HeidiSQL\functions-mariadb.ini */
SHOW TABLES FROM `information_schema`;
SHOW DATABASES;
SHOW OPEN TABLES FROM bucket2 WHERE `in_use`!=0;
USE `bucket2`;
/* "bucket2" 세션 시작 */
SELECT `DEFAULT_COLLATION_NAME` FROM `information_schema`.`SCHEMATA` WHERE `SCHEMA_NAME`='bucket2';
SHOW TABLE STATUS FROM `bucket2`;
SHOW FUNCTION STATUS WHERE `Db`='bucket2';
SHOW PROCEDURE STATUS WHERE `Db`='bucket2';
SHOW TRIGGERS FROM `bucket2`;
SELECT *, EVENT_SCHEMA AS `Db`, EVENT_NAME AS `Name` FROM information_schema.`EVENTS` WHERE `EVENT_SCHEMA`='bucket2';
SELECT * FROM `information_schema`.`COLUMNS` WHERE TABLE_SCHEMA='bucket2' AND TABLE_NAME='user' ORDER BY ORDINAL_POSITION;
SHOW INDEXES FROM `user` FROM `bucket2`;
SELECT * FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE   CONSTRAINT_SCHEMA='bucket2'   AND TABLE_NAME='user'   AND REFERENCED_TABLE_NAME IS NOT NULL;
SELECT * FROM information_schema.KEY_COLUMN_USAGE WHERE   TABLE_SCHEMA='bucket2'   AND TABLE_NAME='user'   AND REFERENCED_TABLE_NAME IS NOT NULL;
SELECT FULL_COLLATION_NAME AS `Collation`, CHARACTER_SET_NAME AS `Charset`, ID AS `Id`, IS_DEFAULT AS `Default`, 0 AS `Sortlen` FROM `information_schema`.COLLATION_CHARACTER_SET_APPLICABILITY ORDER BY `Collation`;
SHOW ENGINES;
SHOW CREATE TABLE `bucket2`.`user`;
SELECT CONSTRAINT_NAME, CHECK_CLAUSE FROM `information_schema`.`CHECK_CONSTRAINTS` WHERE CONSTRAINT_SCHEMA='bucket2' AND TABLE_NAME='user';
SELECT * FROM schedule;
/* 영향 받은 행: 0  찾은 행: 20  경고: 0  지속 시간 1 쿼리: 0.000 초 */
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
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
SELECT * FROM schedule;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
CALL del_schedule('1', '송년회','원례 회의 진행');
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.016 초 */
SELECT * FROM schedule;
/* 영향 받은 행: 0  찾은 행: 20  경고: 0  지속 시간 1 쿼리: 0.000 초 */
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
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
SELECT * FROM schedule;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
REPLACE                     -- AUTO_INCREMENT를 사용할 경우 REPLACE가 더 적합
   INTO schedule            -- 행을 치환하는 작업이기 때문에
VALUES
( 
  22                       
, '반갑습니다'
, '일정을 추가합니다'
, null
, null
, 1
  );
/* 영향 받은 행: 2  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.015 초 */
SELECT * FROM schedule;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
CALL del_schedule('1', '반갑습니다', '');
/* 영향 받은 행: 0  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
SELECT * FROM schedule;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
CALL del_schedule('1', '반갑습니다', '일정을 추가합니다');
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.015 초 */
SELECT * FROM schedule;
/* 영향 받은 행: 0  찾은 행: 20  경고: 0  지속 시간 1 쿼리: 0.000 초 */
SELECT * FROM `information_schema`.`COLUMNS` WHERE TABLE_SCHEMA='bucket2' AND TABLE_NAME='bookmark' ORDER BY ORDINAL_POSITION;
SHOW INDEXES FROM `bookmark` FROM `bucket2`;
SELECT * FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE   CONSTRAINT_SCHEMA='bucket2'   AND TABLE_NAME='bookmark'   AND REFERENCED_TABLE_NAME IS NOT NULL;
SELECT * FROM information_schema.KEY_COLUMN_USAGE WHERE   TABLE_SCHEMA='bucket2'   AND TABLE_NAME='bookmark'   AND REFERENCED_TABLE_NAME IS NOT NULL;
SHOW CREATE TABLE `bucket2`.`bookmark`;
SELECT CONSTRAINT_NAME, CHECK_CLAUSE FROM `information_schema`.`CHECK_CONSTRAINTS` WHERE CONSTRAINT_SCHEMA='bucket2' AND TABLE_NAME='bookmark';
SELECT * FROM `information_schema`.`COLUMNS` WHERE TABLE_SCHEMA='bucket2' AND TABLE_NAME='bucketlist' ORDER BY ORDINAL_POSITION;
SHOW INDEXES FROM `bucketlist` FROM `bucket2`;
SELECT * FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE   CONSTRAINT_SCHEMA='bucket2'   AND TABLE_NAME='bucketlist'   AND REFERENCED_TABLE_NAME IS NOT NULL;
SELECT * FROM information_schema.KEY_COLUMN_USAGE WHERE   TABLE_SCHEMA='bucket2'   AND TABLE_NAME='bucketlist'   AND REFERENCED_TABLE_NAME IS NOT NULL;
SHOW CREATE TABLE `bucket2`.`bucketlist`;
SELECT CONSTRAINT_NAME, CHECK_CLAUSE FROM `information_schema`.`CHECK_CONSTRAINTS` WHERE CONSTRAINT_SCHEMA='bucket2' AND TABLE_NAME='bucketlist';
SELECT  `bucket_id`,  `bucket_title`, LEFT(`bucket_contents`, 256),  `bucket_createdAt`,  `bucket_views`,  `bucket_participants`,  `bucket_milestoneRate`,  `bucket_rec`,  `user_no` FROM `bucket2`.`bucketlist` LIMIT 1000;
-- 개인일정, 타임라인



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
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
-- 개인일정, 타임라인
SELECT * FROM schedule;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
SELECT * FROM `information_schema`.`COLUMNS` WHERE TABLE_SCHEMA='bucket2' AND TABLE_NAME='schedule' ORDER BY ORDINAL_POSITION;
SHOW INDEXES FROM `schedule` FROM `bucket2`;
SELECT * FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE   CONSTRAINT_SCHEMA='bucket2'   AND TABLE_NAME='schedule'   AND REFERENCED_TABLE_NAME IS NOT NULL;
SELECT * FROM information_schema.KEY_COLUMN_USAGE WHERE   TABLE_SCHEMA='bucket2'   AND TABLE_NAME='schedule'   AND REFERENCED_TABLE_NAME IS NOT NULL;
CALL del_schedule('1', '송년회', '원례 회의 진행');
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
-- 개인일정, 타임라인
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 20  경고: 0  지속 시간 1 쿼리: 0.016 초 */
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
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
-- 개인일정, 타임라인
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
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
/* 영향 받은 행: 0  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.015 초 */
CALL check_schedule('김민지', '');
/* 영향 받은 행: 0  찾은 행: 8  경고: 0  지속 시간 1 쿼리: 0.015 초 */
-- 개인일정, 타임라인
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
-- 개인일정, 타임라인
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
CALL del_schedule('1', '송년회', '원례 회의 진행');
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
-- 개인일정, 타임라인
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 20  경고: 0  지속 시간 1 쿼리: 0.000 초 */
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
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
-- 개인일정, 타임라인
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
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
/* 영향 받은 행: 0  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.015 초 */
CALL check_schedule('김민지', '');
/* 영향 받은 행: 0  찾은 행: 8  경고: 0  지속 시간 1 쿼리: 0.015 초 */
-- 개인일정, 타임라인
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
REPLACE                    
   INTO schedule            
VALUES
( 
  25                       
, '반갑습니다'
, '일정을 추가합니다'
, '0000-00-00 00:00:00'
, '0000-00-00 00:00:00'
, 1
  );
/* 영향 받은 행: 2  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
CALL del_schedule('1', '반갑습니다', '일정을 추가합니다');
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 20  경고: 0  지속 시간 1 쿼리: 0.000 초 */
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
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.016 초 */
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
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
/* 영향 받은 행: 2  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 21  경고: 0  지속 시간 1 쿼리: 0.000 초 */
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
/* 영향 받은 행: 0  찾은 행: 0  경고: 0  지속 시간 2 쿼리: 0.000 초 */
CALL del_schedule('1', '송년회', '주말 등산 모임');
/* 영향 받은 행: 1  찾은 행: 0  경고: 0  지속 시간 1 쿼리: 0.000 초 */
SELECT * FROM schedule	;
/* 영향 받은 행: 0  찾은 행: 20  경고: 0  지속 시간 1 쿼리: 0.000 초 */
/* "C:\4st-IT\sql\DDL\1st_PROJECT_ver.1.3.sql" (33.8 KiB) 파일을 쿼리 탭 #4 으로 불러오는 중… */
/* "C:\4st-IT\sql\DDL\1st_PROJECT_ver.1.3.sql" (33.8 KiB) 파일을 쿼리 탭 #4 으로 불러오는 중… */
/* "C:\Users\SHS\Desktop\4_4st_IT_clonefile\sql\DDL\1st_PROJECT_ver.1.2.sql" (33.4 KiB) 파일을 쿼리 탭 #2 으로 불러오는 중… */
/* "C:\Users\SHS\Desktop\4_4st_IT_clonefile\sql\개인일정,타임라인\개인일정.sql" (-1 B) 파일을 쿼리 탭 #3 으로 불러오는 중… */