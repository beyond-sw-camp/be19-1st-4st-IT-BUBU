-- MileStone Query
-- -------------------------------------------------------------- 
-- MileStone 생성 기능
DROP PROCEDURE CreateMilestone;

DELIMITER //

CREATE PROCEDURE CreateMilestone (
       IN p_title VARCHAR(255)
     , IN p_contents TEXT
     , IN p_date datetime
     , IN p_end_date DATETIME
     , IN p_progress INT
     , IN p_bucket_id INT
     , OUT new_milestone_id INT
)
BEGIN
    INSERT INTO MileStone (
          milestone_title
        , milestone_contents
        , milestone_date
        , milestone_end_date
        , milestone_progress
        , bucket_id
    ) VALUES (
          p_title
        , p_contents
        , NOW()                  -- 생성 시간은 현재 시간
        , p_end_date			      -- 
        , IFNULL(p_progress, 0)  -- 기본값 0
        , p_bucket_id
    );

    SET new_milestone_id = LAST_INSERT_ID(); -- 생성된 milestone_id 반환
END //

DELIMITER ;

-- 결과를 받을 변수 준비
SET @new_mid = 0;

-- 마일스톤 생성 호출
CALL CreateMilestone(
    '마일스톤에 데이터 넣기6'
  , '마일스톤 내용입니다6'
  , NOW()     -- 시작날짜
  , NULL      -- 종료날짜
  , NULL      -- 진행률
  , 20        -- bucket_id
  , @new_mid
);

-- 결과 확인
SELECT *
  FROM milestone
 where milestone_id = @new_mid;

SELECT 
       b.bucket_id           AS '버킷번호'
     , b.bucket_title        AS '버킷제목'
     , m.milestone_id        AS '마일스톤번호'
     , m.milestone_title     AS '마일스톤제목'
     , m.milestone_contents  AS '마일스톤내용'
     , m.milestone_date      AS '시작일'
     , m.milestone_end_date  AS '종료일'
     , m.milestone_progress  AS '진행률'
FROM 
    BucketList b
JOIN 
    MileStone m ON b.bucket_id = m.bucket_id
WHERE 
    b.bucket_id = 20;  -- 보고 싶은 버킷리스트 ID

-- -------------------------------------------------------------- 
-- MileStone 조회 기능
DELIMITER //

CREATE PROCEDURE GetMilestone (
    IN p_milestone_id INT
)
BEGIN
    -- 해당 마일스톤 ID의 정보 조회
    SELECT *
    FROM MileStone
    WHERE milestone_id = p_milestone_id;
END //

DELIMITER ;


-- 1. 마일스톤 조회
CALL GetMilestone(1);
 


-- -------------------------------------------------------------- 
-- MileStone 수정 기능(마일스톤 제목, 내용 수정)
DELIMITER //

CREATE PROCEDURE UpdateMilestone (
       IN p_milestone_id INT
     , IN p_title VARCHAR(255)
     , IN p_contents TEXT
)
BEGIN
    -- 제목과 내용만 수정
    UPDATE MileStone
    SET
          milestone_title = p_title
        , milestone_contents = p_contents
    WHERE
          milestone_id = p_milestone_id;

    -- 수정된 마일스톤 확인
    SELECT * FROM MileStone WHERE milestone_id = p_milestone_id;
END //

DELIMITER ;

-- 1. 마일스톤 제목,내용 수정하기
CALL UpdateMilestone(
       21                        -- 수정할 milestone_id
     , '마일스톤 제목 수정하기'
     , '수정된 내용입니다.'
);

-- -------------------------------------------------------------
-- MileStone 진행률 변경(기존보다 낮게 불가능, 0~100 사이의 값만 가능)
DELIMITER //

CREATE PROCEDURE UpdateMilestoneProgress (
       IN p_milestone_id INT
     , IN p_new_progress INT
)
BEGIN
    DECLARE v_current_progress INT DEFAULT NULL;
    DECLARE v_bucket_id INT;
    DECLARE v_error_message VARCHAR(255);

    -- 1. milestone_id 유효성 체크 및 현재 진행률, 버킷ID 가져오기
    SELECT 
	       milestone_progress
		  , bucket_id
    INTO 
	       v_current_progress
		  , v_bucket_id
    FROM MileStone
    WHERE milestone_id = p_milestone_id;

    -- 2. milestone_id 존재하지 않으면 에러
    IF v_current_progress IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '해당 milestone_id가 존재하지 않습니다.';

    -- 3. 진행률 범위 확인
    ELSEIF p_new_progress < 0 OR p_new_progress > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '진행률은 0에서 100 사이의 값이어야 합니다.';

    -- 4. 기존보다 낮은 값이면 에러
    ELSEIF p_new_progress < v_current_progress THEN
        SET v_error_message = CONCAT('진행률은 기존보다 낮을 수 없습니다. 현재 진행률: ', CAST(v_current_progress AS CHAR));
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = v_error_message;

    ELSE
        -- 5. 마일스톤 업데이트
        UPDATE MileStone
        SET 
             milestone_progress = p_new_progress
           , milestone_end_date = IF(p_new_progress = 100, NOW(), milestone_end_date)
        WHERE milestone_id = p_milestone_id;

        -- 6. 버킷리스트도 함께 업데이트
        UPDATE BucketList
        SET bucket_milestoneRate = p_new_progress
        WHERE bucket_id = v_bucket_id;

        -- 7. 결과 반환
        SELECT * FROM MileStone WHERE milestone_id = p_milestone_id;
    END IF;
END //

DELIMITER ;


-- 1. MileStone의 진행률 변경
CALL UpdateMilestoneProgress(25, 76);  -- milestone_id / milestone_progress, 

-- 2. 기존 진행률보다 낮은 값 입력 -> error
CALL UpdateMilestoneProgress(25, 60);  -- milestone_id / milestone_progress, 



-- -------------------------------------------------------------- 
-- MileStone 완료 기능(종료일, 진행도 100)
DELIMITER //

CREATE PROCEDURE CompleteMilestoneSimple (
    IN p_milestone_id INT
)
BEGIN
    DECLARE v_bucket_id INT;

    -- 1. MileStone 종료 처리 및 bucket_id 가져오기
    SELECT bucket_id INTO v_bucket_id
    FROM MileStone
    WHERE milestone_id = p_milestone_id;

    -- 2. MileStone 종료 처리
    UPDATE MileStone
    SET 
        milestone_end_date = NOW(),
        milestone_progress = 100
    WHERE
        milestone_id = p_milestone_id;

    -- 3. 버킷리스트에 진행률 반영
    UPDATE BucketList
    SET bucket_milestoneRate = 100
    WHERE bucket_id = v_bucket_id;

    -- 4. 결과 확인
    SELECT * FROM MileStone WHERE milestone_id = p_milestone_id;
END //

DELIMITER ;

-- 1. MileStone 완료 처리
CALL CompleteMilestoneSimple(25); 



-- -------------------------------------------------------------- 
-- MileStone 삭제 기능
DELIMITER //

CREATE PROCEDURE DeleteMilestone (
    IN p_milestone_id INT
)
BEGIN
    -- 삭제 전에 해당 마일스톤이 존재하는지 확인
    IF EXISTS (SELECT 1 FROM MileStone WHERE milestone_id = p_milestone_id) THEN

        DELETE FROM MileStone
        WHERE milestone_id = p_milestone_id;

        SELECT CONCAT('마일스톤 ID ', p_milestone_id, ' 이(가) 삭제되었습니다.') AS message;

    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '해당 마일스톤 ID가 존재하지 않습니다.';
    END IF;
END //

DELIMITER ;

-- 1. 마일스톤 삭제 실행
CALL DeleteMilestone(25);
-- 2. 삭제 여부 확인
CALL GetMilestone(25);
-- -----------------------------


