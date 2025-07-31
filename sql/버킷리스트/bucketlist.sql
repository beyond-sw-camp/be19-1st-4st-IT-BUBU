-- 버킷리스트 조회 기능
-- 조회 시 bucket_views 버킷리스트 조회수 1씩증가

START TRANSACTION;

UPDATE BucketList
SET bucket_views = IFNULL(bucket_views, 0) + 1
WHERE bucket_id = 23;

SELECT * 
  FROM BucketList
WHERE bucket_id = 23;

COMMIT;

-- 버킷리스트 생성 기능
DELIMITER //

CREATE PROCEDURE CreateBucketList (
    IN p_title VARCHAR(255),
    IN p_contents TEXT,
    IN p_user_no INT,
    IN p_views INT,
    IN p_participants INT,
    IN p_milestoneRate INT,
    IN p_rec INT
)
BEGIN
    INSERT INTO BucketList (
        bucket_title, bucket_contents, bucket_createdAt,
        bucket_views, bucket_participants, bucket_milestoneRate, bucket_rec, user_no
    ) VALUES (
        p_title, p_contents, NOW(),
        p_views, p_participants, p_milestoneRate, p_rec, p_user_no
    );
END //

DELIMITER ;

CALL CreateBucketList(
    '전국 맛집 투어',
    '8도의 맛집 탐방하고 작성한 내용',
    1,          -- user_no
    NULL,          -- bucket_views
    NULL,       -- participants
    NULL,       -- milestoneRate
    NULL        -- rec
);

-- SELECT *
--   FROM bucketlist
--  WHERE bucket_title = '전국 맛집 투어'; 


-- 버킷리스트 수정 기능(제목,내용)
DELIMITER $$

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
END $$

DELIMITER ;

CALL UpdateBucketList(
    23, -- 수정할 bucket_id 
    '버킷 제목 수정',
    '내용도 수정!'
);

-- SELECT * 
--   FROM BucketList
-- WHERE bucket_id = 23;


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

CALL DeleteBucketList(23);	-- 삭제할 bucket_id 

-- SELECT * 
--   FROM BucketList
-- WHERE bucket_id = 23;


