-- MileStone Query

SELECT * 
  FROM milestone;

-- -------------------------------------------------------------- 
-- MileStone 생성 기능
DELIMITER //

CREATE PROCEDURE CreateMilestone (
    IN p_title VARCHAR(255),
    IN p_contents TEXT,
    IN p_end_date DATETIME,
    IN p_progress INT,
    IN p_bucket_id INT,
    OUT new_milestone_id INT
)
BEGIN
    INSERT INTO MileStone (
        milestone_title,
        milestone_contents,
        milestone_date,
        milestone_end_date,
        milestone_progress,
        bucket_id
    ) VALUES (
        p_title,
        p_contents,
        NOW(),              -- 생성 시간은 현재 시간
        p_end_date,			 -- 종료 시간은 default 0 
        IFNULL(p_progress, 0), -- 기본값 0
        p_bucket_id
    );

    SET new_milestone_id = LAST_INSERT_ID(); -- 생성된 milestone_id 반환
END //

DELIMITER ;

-- 결과를 받을 변수 준비
SET @new_mid = 0;

-- 마일스톤 생성 호출
CALL CreateMilestone(
    '마일스톤에 데이터 넣기4',
    '마일스톤 내용입니다4',
    NULL,
    NULL,
    23,        -- bucket_id
    @new_mid
);

-- 결과 확인
SELECT *
  FROM milestone
 where milestone_id = @new_mid;

-- -------------------------------------------------------------- 


