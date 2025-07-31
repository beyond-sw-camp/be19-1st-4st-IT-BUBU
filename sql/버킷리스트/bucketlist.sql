-- BucketList Query
-- -----------------------------------------------------------------
-- 버킷리스트 조회 기능
-- 조회 시 bucket_views 버킷리스트 조회수 1씩증가

START TRANSACTION;

UPDATE BucketList
SET bucket_views = IFNULL(bucket_views, 0) + 1
WHERE bucket_id = 21;

SELECT * 
  FROM BucketList
WHERE bucket_id = 21;

COMMIT;

-- -----------------------------------------------------------------
-- 버킷리스트 생성 기능
DELIMITER //

CREATE PROCEDURE CreateBucketList (
    IN p_title VARCHAR(255),
    IN p_contents TEXT,
    IN p_user_no INT,
    IN p_views INT,
    IN p_participants INT,
    IN p_milestoneRate INT,
    IN p_rec INT,
    OUT new_bucket_id INT
)
BEGIN
    -- 기본값 처리 (필요 시 NULL → 0 설정 가능)
    SET p_views = IFNULL(p_views, 0);

    -- INSERT 실행
    INSERT INTO BucketList (
        bucket_title, bucket_contents, bucket_createdAt,
        bucket_views, bucket_participants, bucket_milestoneRate, bucket_rec, user_no
    ) VALUES (
        p_title, p_contents, NOW(),
        p_views, p_participants, p_milestoneRate, p_rec, p_user_no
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
    '전국 맛집 투어',
    '8도의 맛집 탐방하고 작성한 내용',
    1,         -- user_no
    NULL,      -- bucket_views (자동으로 0 처리됨)
    NULL,      -- participants
    NULL,      -- milestoneRate
    NULL,      -- rec
    @new_id    -- 생성된 bucket_id 반환
);

-- -----------------------------------------------------------------
-- 버킷리스트 수정 기능(제목,내용)
DELIMITER //

CREATE PROCEDURE UpdateBucketList (
    IN p_bucket_id INT,
    IN p_title VARCHAR(255),
    IN p_contents TEXT
)
BEGIN
    UPDATE BucketList
    SET 
        bucket_title = p_title,
        bucket_contents = p_contents,
        bucket_createdAt = NOW()
    WHERE
        bucket_id = p_bucket_id;
END //

DELIMITER ;

-- 1. 버킷리스트 수정 실행
CALL UpdateBucketList(
    21, -- 수정할 bucket_id 
    '버킷 제목 수정',
    '내용도 수정!'
);

-- 2. 수정된 버킷리스트 전체 정보 확인
SELECT * FROM BucketList WHERE bucket_id = 21;


-- ----------------------------------------------------------
-- 버킷리스트 삭제 기능  
DELIMITER //

CREATE PROCEDURE DeleteBucketList (
    IN p_bucket_id INT
)
BEGIN
    DELETE FROM BucketList
    WHERE bucket_id = p_bucket_id;
END //

DELIMITER ;

-- 1. 버킷리스트 삭제 실행 (bucket_id로 삭제)
CALL DeleteBucketList(3);	-- 삭제할 bucket_id 

-- 2. 버킷리스트 삭제 여부 조회
SELECT * FROM BucketList WHERE bucket_id = 3;

-- ----------------------------------------------------------
-- 버킷리스트 추천 기능 (한 사람이 여러번 추천은 할 수 없음)

DELIMITER //

CREATE PROCEDURE RecommendBucketList (
    IN p_user_no INT,
    IN p_bucket_id INT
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
    END IF;
END //

DELIMITER ;


-- 1. 버킷리스트 추천 누르기
CALL RecommendBucketList(4, 21); -- user_no = 4, bucket_id = 21

-- 2. 추천수 증가 확인
SELECT bucket_rec FROM bucketlist WHERE bucket_id = 21;

-- ----------------------------------------------------------
-- 버킷리스트를 북마크하기
DELIMITER //

CREATE PROCEDURE AddBookmark (
    IN p_user_no INT,
    IN p_bucket_id INT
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

-- 1. 버킷리스트를 북마크 하기
CALL AddBookmark(1, 15);  -- 1번 유저가 23번 버킷을 북마크

-- 2. 유저의 북마크 목록 조회
SELECT 
       b.user_no
	  , b.bucket_id
     , bl.bucket_title
  FROM 
    bookmark b JOIN BucketList bl ON b.bucket_id = bl.bucket_id
 WHERE b.user_no = 1;	-- 1번 유저의 북마크 목록 확인

-- ----------------------------------------------------------
-- 북마크에 있는 버킷리스트 삭제하기

DELIMITER //

CREATE PROCEDURE DeleteBookmark (
    IN p_user_no INT,
    IN p_bucket_id INT
)
BEGIN
    -- 존재 여부 확인
    IF EXISTS (
        SELECT 1 FROM BookMark
        WHERE user_no = p_user_no AND bucket_id = p_bucket_id
    ) THEN
        DELETE FROM BookMark
        WHERE user_no = p_user_no AND bucket_id = p_bucket_id;
    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '해당 북마크가 존재하지 않습니다.';
    END IF;
END //

DELIMITER ;

-- 1. 북마크 목록에서 버킷리스트 삭제하기
CALL DeleteBookmark(1, 20);  -- 1번 유저가 20번 버킷을 북마크에서 제거

-- 2. 북마크 목록에서 버킷리스트 삭제 여부 확인
SELECT 
       b.user_no
	  , b.bucket_id
     , bl.bucket_title
  FROM 
    bookmark b JOIN BucketList bl ON b.bucket_id = bl.bucket_id
 WHERE b.user_no = 1;	-- 1번 유저의 북마크 목록 확인









