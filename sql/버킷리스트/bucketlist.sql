-- BucketList Query
-- -----------------------------------------------------------------
-- 버킷리스트 조회 기능
-- 조회 시 bucket_views 버킷리스트 조회수 1씩증가
DROP PROCEDURE ViewBucketList;

DELIMITER //

CREATE PROCEDURE ViewBucketList (
    IN p_bucket_id INT
)
BEGIN
    -- 1. 조회수 1 증가
    UPDATE BucketList
    SET bucket_views = IFNULL(bucket_views, 0) + 1
    WHERE bucket_id = p_bucket_id;

    -- 2. 해당 버킷리스트 상세 정보 조회
    SELECT 
          u.user_id          AS '작성자ID'
        , b.bucket_id        AS '버킷번호' 
        , b.bucket_title     AS '버킷제목'
        , b.bucket_contents  AS '버킷내용'
        , b.bucket_createdAt AS '작성일'
        , b.bucket_views     AS '조회수'
        , b.bucket_rec       AS '추천수'
    FROM BucketList b
    JOIN User u ON b.user_no = u.user_no
    WHERE b.bucket_id = p_bucket_id;
END //

DELIMITER ;

CALL ViewBucketList(21);
-- ----------------------------------------------------------------
-- 버킷리스트 참여인원수 조회
DROP PROCEDURE GetBucketParticipantCount;

DELIMITER //

CREATE PROCEDURE GetBucketParticipantCount (
    IN p_bucket_id INT
)
BEGIN
    SELECT 
        b.bucket_id,
        b.bucket_title,
        COUNT(p.join_no) AS participant_count
    FROM 
        BucketList b
    LEFT JOIN 
        Participant p 
        ON b.bucket_id = p.bucket_id
    WHERE 
        b.bucket_id = p_bucket_id
    GROUP BY 
        b.bucket_id, b.bucket_title;
END //

DELIMITER ;


CALL GetBucketParticipantCount(3);

-- -----------------------------------------------------------------
-- 버킷리스트 생성 기능
DROP PROCEDURE CreateBucketList;

DELIMITER //

CREATE PROCEDURE CreateBucketList (
       IN p_title VARCHAR(255)
     , IN p_contents TEXT
     , IN p_user_no INT
     , IN p_views INT
     , IN p_participants INT
     , IN p_milestoneRate INT
     , IN p_rec INT
     , OUT new_bucket_id INT
)
BEGIN
    -- 기본값 처리 (필요 시 NULL → 0 설정 가능)
    SET p_views = IFNULL(p_views, 0);
    SET p_rec = IFNULL(p_views, 0);

    -- INSERT 실행
    INSERT INTO BucketList (
          bucket_title
		  , bucket_contents
		  , bucket_createdAt
		  , bucket_views
		  , bucket_participants
		  , bucket_milestoneRate
		  , bucket_rec
		  , user_no
    ) VALUES (
          p_title
		  , p_contents
		  , NOW()
		  , p_views
		  , p_participants
		  , p_milestoneRate
		  , p_rec
		  , p_user_no
    );

    -- 생성된 PK 반환
    SET new_bucket_id = LAST_INSERT_ID();

    -- 해당 레코드 전체 반환
    SELECT * FROM BucketList WHERE bucket_id = new_bucket_id;
END //
DELIMITER ;

-- OUT 파라미터 받을 변수 선언
SET @new_id = 0;

-- 프로시저 호출
CALL CreateBucketList(
       '세계 여행을 떠나자'
     , '세계 여행을 떠나고 싶다~'
     , 1         -- user_no
     , NULL      -- bucket_views (자동으로 0 처리됨)
     , NULL      -- participants
     , NULL      -- milestoneRate
     , NULL      -- bucket_rec (자동으로 0 처리됨)
     , @new_id   -- 생성된 bucket_id 반환
);

-- -----------------------------------------------------------------
-- 버킷리스트 수정 기능(제목,내용)
DROP PROCEDURE UpdateBucketList;

DELIMITER //

CREATE PROCEDURE UpdateBucketList (
       IN p_bucket_id INT
     , IN p_title VARCHAR(255)
     , IN p_contents TEXT
)
BEGIN
    UPDATE BucketList
       SET 
          bucket_title = p_title
        , bucket_contents = p_contents
        , bucket_createdAt = NOW()
     WHERE
          bucket_id = p_bucket_id;
        
		 -- 수정된 버킷리스트 전체 정보 확인   
       SELECT * FROM BucketList WHERE bucket_id = p_bucket_id;
END //


DELIMITER ;

-- 1. 버킷리스트 수정 실행
CALL UpdateBucketList(
       28 -- 수정할 bucket_id 
     , '경기 맛집 투어'
     , '서울에서 경기도 맛집으로!'
);


-- ----------------------------------------------------------
-- 버킷리스트 삭제 기능  
-- 버킷리스트를 삭제 하면 
DROP PROCEDURE DeleteBucketList;

DELIMITER //

CREATE PROCEDURE DeleteBucketList (
    IN p_bucket_id INT
)

BEGIN
    SET FOREIGN_KEY_CHECKS = 0;
    -- 자식 테이블들부터 삭제 (순서 중요)
    DELETE FROM BucketListComment WHERE bucket_id = p_bucket_id;
    DELETE FROM Participant WHERE bucket_id = p_bucket_id;
    DELETE FROM Recommend WHERE bucket_id = p_bucket_id;
    DELETE FROM BookMark WHERE bucket_id = p_bucket_id;
    DELETE FROM MileStone WHERE bucket_id = p_bucket_id;
    DELETE FROM JoinRequest WHERE bucket_id = p_bucket_id;
    DELETE FROM Goalshared WHERE bucket_id = p_bucket_id;
    DELETE FROM JoinRequest WHERE bucket_id = p_bucket_id;
    
    -- 마지막으로 버킷리스트 삭제
    DELETE FROM BucketList WHERE bucket_id = p_bucket_id;

    -- 삭제 결과 메시지
    SELECT CONCAT('버킷 ID ', p_bucket_id, ' 삭제 완료') AS message;

END //

DELIMITER ;
 
-- 1. 버킷리스트 삭제 실행 (bucket_id로 삭제)
CALL DeleteBucketList(28);	-- 삭제할 bucket_id 

-- 2. 버킷리스트 삭제 여부 조회
SELECT * FROM BucketList WHERE bucket_id = 28;



-- ----------------------------------------------------------
-- 버킷리스트 추천 기능 (한 사람이 여러번 추천은 할 수 없음)
DROP PROCEDURE RecommendBucketList;

DELIMITER //

CREATE PROCEDURE RecommendBucketList (
       IN p_user_no INT
     , IN p_bucket_id INT
)
BEGIN
    -- 이미 추천했는지 확인
    IF EXISTS (
       SELECT 1
         FROM Recommend
        WHERE user_no = p_user_no AND bucket_id = p_bucket_id
    ) THEN
       SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = '이미 이 버킷리스트를 추천했습니다.';
    ELSE
       -- 추천 기록 INSERT
       INSERT INTO Recommend (user_no, bucket_id)
       VALUES (p_user_no, p_bucket_id);

       -- 버킷리스트 추천 수 증가
       UPDATE BucketList
          SET bucket_rec = IFNULL(bucket_rec, 0) + 1
        WHERE bucket_id = p_bucket_id;

       -- 추천 결과 확인
       SELECT CONCAT('추천 완료: bucket_id = ', p_bucket_id) AS message;
        
       -- 추천수 증가 확인 & 추천한 사람 확인
       SELECT 
             b.bucket_id    AS '버킷번호'
           , b.bucket_title AS '버킷제목'   
           , b.bucket_rec   AS '버킷추천수'
           , u.user_id      AS '추천한 사람id'
         FROM bucketlist b 
			JOIN Recommend r ON b.bucket_id = r.bucket_id
         JOIN User u ON r.user_no = u.user_no
        WHERE b.bucket_id = p_bucket_id;
    END IF;
END //

DELIMITER ;


-- 1. 버킷리스트 추천 누르기
-- 이미 추천 누른 사람은 추천 불가능
CALL RecommendBucketList(2, 30); -- user_no (추천누르는사람 번호) / bucket_id  (버킷번호)

-- 2. 추천 안 한 사람이 추천 누르기
CALL RecommendBucketList(5, 30);



-- ----------------------------------------------------------
-- 버킷리스트를 북마크하기


DELIMITER //

CREATE PROCEDURE AddBookmark (
       IN p_user_no INT
     , IN p_bucket_id INT
)
BEGIN
    -- 변수 선언은 BEGIN 바로 아래에서만 가능
    DECLARE new_no INT;

    -- 중복 여부 확인
    IF EXISTS (
          SELECT 1 FROM BookMark
          WHERE user_no = p_user_no AND bucket_id = p_bucket_id
    ) THEN
          SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = '이미 북마크에 추가된 버킷리스트입니다.';
    ELSE
          -- 새 bookmark_no 생성 (AUTO_INCREMENT 없이 MAX+1)
          SELECT IFNULL(MAX(bookmark_no), 0) + 1 INTO new_no FROM BookMark;
          INSERT INTO BookMark (bookmark_no, bucket_id, user_no)
          VALUES (new_no, p_bucket_id, p_user_no);
    END IF;
END //

DELIMITER ;

SELECT * FROM bookmark;
-- 1. 버킷리스트를 북마크 하기
CALL AddBookmark(10, 10);  -- user_no / bucket_id

-- 2. 유저의 북마크 목록 조회
SELECT 
       b.user_no       AS '유저번호' 
	  , b.bucket_id     AS '버킷번호'
     , bl.bucket_title AS '버킷리스트 제목'
  FROM 
    bookmark b JOIN BucketList bl ON b.bucket_id = bl.bucket_id
 WHERE b.user_no = 10;	-- 10번 유저의 북마크 목록 확인

-- ----------------------------------------------------------
-- 북마크에 있는 버킷리스트 삭제하기

DELIMITER //

CREATE PROCEDURE DeleteBookmark (
       IN p_user_no INT
     , IN p_bucket_id INT
)
BEGIN
    -- 존재 여부 확인
    IF EXISTS (
          SELECT 1 FROM BookMark
          WHERE user_no = p_user_no AND bucket_id = p_bucket_id
    ) THEN
          DELETE FROM BookMark
          WHERE user_no = p_user_no AND bucket_id = p_bucket_id;
          SELECT '북마크가 성공적으로 삭제되었습니다.' AS message;
    ELSE
          SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = '해당 북마크가 존재하지 않습니다.';
    END IF;
END //

DELIMITER ;

-- 1. 북마크 목록에서 버킷리스트 삭제하기
CALL DeleteBookmark(10, 10);  -- user_no / bucket_id

-- 2. 북마크 목록에서 버킷리스트 삭제 여부 확인
SELECT 
       b.user_no        AS '유저번호' 
	  , b.bucket_id      AS '버킷번호' 
     , bl.bucket_title  AS '버킷리스트 제목'
  FROM 
    bookmark b JOIN BucketList bl ON b.bucket_id = bl.bucket_id
 WHERE b.user_no = 10;	-- 10번 유저의 북마크 목록 확인

-- ----------------------------------------------------------
-- 버킷리스트에 댓글 달기

DELIMITER //

CREATE PROCEDURE AddBucketListComment (
       IN p_bucket_comment TEXT
     , IN p_bucket_id INT
     , IN p_user_no INT
     , IN p_join_no INT
)
BEGIN
    DECLARE v_valid_participant INT DEFAULT 0;

    -- 해당 join_no가 bucket_id에 속하고
    SELECT COUNT(*)
      INTO v_valid_participant
      FROM Participant
     WHERE join_no = p_join_no
       AND bucket_id = p_bucket_id;
       
    -- 조건 미충족 시 에러 발생
    IF v_valid_participant = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '댓글을 달 수 있는 유효한 참여자가 아닙니다.';
    ELSE
        -- 댓글 삽입 (bcomment_id는 AUTO_INCREMENT, bcomment_date는 NOW() 기본값 사용)
        INSERT INTO BucketListComment (
             bucket_comment
			  , bucket_id
			  , join_no
			  , user_no
        )
        VALUES (
             p_bucket_comment
			  , p_bucket_id
			  , p_join_no
			  , p_user_no
        );

        -- 마지막으로 삽입된 댓글 확인
        SELECT *
          FROM BucketListComment
         WHERE bcomment_id = LAST_INSERT_ID();
    END IF;
END //

DELIMITER ;

-- 1) 권한 없는 사람이 댓글 달 때
CALL AddBucketListComment(
       '여기 진짜 가보고 싶어요!'
     , 19   -- bucket_id
     , 1    -- user_no
     , 1    -- join_no (참여자 join_no)
);

-- 2) 권한이 있는 사람이 댓글 달기
CALL AddBucketListComment(
       '저도 돈만 있으면 가고 싶어요....'
     , 1    -- bucket_id
     , 1    -- user_no
     , 1    -- join_no (참여자 join_no)
);


-- 3) 버킷리스트에 작성된 댓글 확인
SELECT 
       c.bcomment_id    AS '댓글번호'
     , b.bucket_title   AS '글제목'
     , c.bucket_comment AS '댓글내용'
     , c.bcomment_date  AS '작성시간'
     , u.user_id        AS '댓글작성자ID'
  FROM bucketlistcomment c 
  JOIN BucketList b ON c.bucket_id = b.bucket_id
  JOIN User u ON c.user_no = u.user_no
 WHERE c.bucket_id = 1;

-- ----------------------------------------------------------
-- 버킷리스트 작성한 댓글 수정(댓글을 작성한 사람만 수정 가능)
DELIMITER //

CREATE PROCEDURE UpdateBucketListComment (
       IN p_bcomment_id INT
     , IN p_user_no INT
     , IN p_new_comment TEXT
)
BEGIN
    -- 본인 댓글인지 확인
    IF EXISTS (
          SELECT 1
            FROM BucketListComment
           WHERE bcomment_id = p_bcomment_id AND user_no = p_user_no
    ) THEN
          UPDATE BucketListComment
          SET bucket_comment = p_new_comment,
              bcomment_date = NOW()
           WHERE bcomment_id = p_bcomment_id;
        
          SELECT '댓글이 성공적으로 수정되었습니다.' AS message;
       ELSE
          SELECT '오류: 본인이 작성한 댓글만 수정할 수 있습니다.' AS error;
    END IF;
END //

DELIMITER ;

-- 1) 남의 댓글 수정 시도
CALL UpdateBucketListComment(1, 1, '남의 댓글 수정 눌러버리기');

-- 2) 본인이 직접 댓글 수정
CALL UpdateBucketListComment(1, 2, '댓글 내용 수정합니다!!!!!!');

-- 2) 수정된 댓글 확인하기
SELECT 
       c.bcomment_id    AS '댓글번호'
     , c.bucket_comment AS '댓글내용'
     , c.bcomment_date  AS '작성시간'
     , u.user_id        AS '댓글작성자ID'
  FROM bucketlistcomment c 
  JOIN BucketList b ON c.bucket_id = b.bucket_id
  JOIN User u ON c.user_no = u.user_no
 WHERE u.user_no  = 2;

-- -----------------------------------------------------------
-- 버킷리스트에 작성한 댓글 삭제(댓글 작성한 사람만 삭제 가능) 
DELIMITER //

CREATE PROCEDURE DeleteBucketListComment (
       IN p_bcomment_id INT
     , IN p_user_no INT
)
BEGIN
    -- 댓글 존재 여부 확인
    IF NOT EXISTS (
          SELECT 1
            FROM BucketListComment
           WHERE bcomment_id = p_bcomment_id
    ) THEN
          SELECT '오류: 해당 댓글이 존재하지 않습니다.' AS error;

    -- 작성자 본인인지 확인
    ELSEIF NOT EXISTS (
          SELECT 1
            FROM BucketListComment
           WHERE bcomment_id = p_bcomment_id AND user_no = p_user_no
    ) THEN
          SELECT '오류: 본인이 작성한 댓글만 삭제할 수 있습니다.' AS error;

    -- 삭제 실행
    ELSE
          DELETE FROM BucketListComment
           WHERE bcomment_id = p_bcomment_id;

          SELECT '댓글이 성공적으로 삭제되었습니다.' AS message;
       END IF;
END //

DELIMITER ;

SELECT * FROM bucketlistcomment;

-- 1) 남의 댓글을 삭제하려고 할 때
CALL DeleteBucketListComment(2, 2); -- bcomment_id , user_no
-- 2) 내가 작성한 댓글을 삭제할 때
CALL DeleteBucketListComment(1, 2); -- bcomment_id , user_no
-- 3) 댓글 삭제 여부 확인
SELECT 
       b.bcomment_id
	  , b.bucket_comment
	  , b.bcomment_date
	  , u.user_id	  
  FROM bucketlistcomment b JOIN user u ON b.user_no = u.user_no 
 WHERE u.user_no=1;
 
 
 