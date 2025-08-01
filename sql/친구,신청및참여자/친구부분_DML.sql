SELECT * FROM USER;

SELECT * FROM friend;

SELECT * FROM GoalShared;

SELECT *FROM BucketList;

-- 친구 목록 조회

SELECT 
		 f.friend_name
	  , f.friend_date 
 	
  FROM Friend f
  JOIN USER u ON u.user_no = f.user_no
 WHERE f.user_no = 1;


-- 친구 상세정보조회

SELECT 
		 f.friend_name
	  , f.friend_date 
 	  , u.user_gender
     , u.user_phone
	  , u.user_interest
	  , u.user_img 
  FROM Friend f
  JOIN USER u ON u.user_no = f.user_no
 WHERE f.user_no = 1;


-- 친구 추가 

INSERT 
  INTO friend 
 (friend_name, friend_date, user_no)
VALUES 
('건희','2023-05-14 12:00:00','1');


-- 친구 삭제

DELETE FROM Friend
 WHERE 
       friend_name LIKE '%건희%';


-- ------------------------------

-- 공유한 버킷리스트 조회

SELECT  
        b.bucket_title AS 버킷리스트제목	     
	  ,  f.friend_name AS 친구이름
	  ,  g.shared_status AS 공유상태
  FROM  bucketlist b
  JOIN  GoalShared g ON (b.bucket_id = g.bucket_id)
  JOIN  friend f ON (g.friend_no = f.friend_no)
  JOIN  USER u ON (b.user_no = u.user_no) 
 WHERE  u.user_name LIKE '%김민지%'  ;



-- 공유 버킷리스트 생성


DROP PROCEDURE IF EXISTS AddBucketShare;

DELIMITER //

CREATE PROCEDURE AddBucketShare (
    IN p_user_name    VARCHAR(255),
    IN p_friend_name  VARCHAR(255),
    IN p_bucket_title VARCHAR(255)
)
BEGIN 

    DECLARE v_user_no INT;
    DECLARE v_bucket_id INT;
    DECLARE v_friend_no INT;
  
    -- 1. 사용자를 기반으로 user_no 조회 
    SELECT user_no INTO v_user_no
    FROM User
    WHERE user_name = p_user_name;

    -- 2. 해당 사용자가 작성한 버킷리스트 중에서 title로 bucket_id 조회
    SELECT bucket_id INTO v_bucket_id
    FROM BucketList
    WHERE bucket_title = p_bucket_title
      AND user_no = v_user_no;

    -- 3. 해당 사용자의 친구 중에서 friend_name으로 friend_no 조회
    SELECT friend_no INTO v_friend_no
    FROM Friend
    WHERE user_no = v_user_no
      AND friend_name = p_friend_name;

    -- 4. 중복 방지: 이미 공유된 경우는 INSERT 안 함
    IF NOT EXISTS (
        SELECT 1
        FROM Goalshared
        WHERE friend_no = v_friend_no
          AND bucket_id = v_bucket_id
    ) THEN
        INSERT INTO Goalshared (friend_no, bucket_id, shared_status)
        VALUES (v_friend_no, v_bucket_id, 'WAITING');
    END IF;

END;
//

DELIMITER ;


CALL AddBucketShare('김민지', '지수', '세계일주');



-- 공유 버킷리스트 수정

DROP PROCEDURE IF EXISTS ChangeBucketShare;

DELIMITER //

CREATE PROCEDURE ChangeBucketShare (
     
   IN p_user_name VARCHAR(255),
   IN p_friend_name VARCHAR(255),
   IN p_bucket_title VARCHAR(255),
   IN p_shared_status ENUM('WAITING', 'ACCEPTED', 'REJECTED')
)  
BEGIN
    DECLARE v_user_no INT;
    DECLARE v_friend_no INT;
    DECLARE v_bucket_id INT;

    -- 사용자 번호 조회
    SELECT user_no INTO v_user_no
    FROM User
    WHERE user_name = p_user_name;

    -- 친구 번호 조회
    SELECT friend_no INTO v_friend_no
    FROM Friend
    WHERE user_no = v_user_no AND friend_name = p_friend_name;

    -- 버킷 번호 조회
    SELECT bucket_id INTO v_bucket_id
    FROM BucketList
    WHERE bucket_title = p_bucket_title AND user_no = v_user_no;

    -- 공유 상태 업데이트
    UPDATE Goalshared
    SET shared_status = p_shared_status
    WHERE friend_no = v_friend_no AND bucket_id = v_bucket_id;
END;
//

DELIMITER ;

CALL ChangeBucketShare('김민지', '지수', '세계일주', 'REJECTED');


-- 공유한 버킷리스트 삭제


DROP PROCEDURE IF EXISTS DeleteBucketShare;


DELIMITER //

CREATE PROCEDURE DeleteBucketShare (
   
  IN p_user_name VARCHAR(255),
  IN p_friend_name VARCHAR(255),
  IN p_bucket_title VARCHAR(255)
)
BEGIN
  DECLARE v_user_no INT;
  DECLARE v_friend_no INT;
  DECLARE v_bucket_id INT;
  
  -- 1. 사용자 번호 조회
  SELECT user_no INTO v_user_no
    FROM user
   WHERE user_name = p_user_name; 
  
  -- 2. 친구 번호 조회
  
  SELECT friend_no INTO v_friend_no
    FROM friend
   WHERE user_no = v_user_no
	  AND friend_name = p_friend_name; 
  
  -- 3. 버킷리스트 번호 조회

 SELECT bucket_id INTO v_bucket_id
   FROM bucketlist
  WHERE bucket_title = p_bucket_title
    AND user_no = v_user_no;
	  
   -- 4. 삭제
	
	DELETE FROM GoalShared
	 WHERE friend_no = v_friend_no
	   AND bucket_id = v_bucket_id;
		
END;
//

DELIMITER ;	  


CALL DeleteBucketShare('김민지', '지민', '세계일주');





