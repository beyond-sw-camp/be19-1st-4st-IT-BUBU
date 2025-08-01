
SELECT *
  FROM
JoinRequest;

SELECT *
  FROM
Participant;



-- 참여 신청  ----------------------------------------------------------


DROP PROCEDURE IF EXISTS RequestJoin;

DELIMITER //

CREATE PROCEDURE RequestJoin (
    IN p_user_no INT,
    IN p_bucket_id INT,
    IN p_request_date DATETIME
)
BEGIN
    -- 중복 신청 방지
    IF NOT EXISTS (
        SELECT 1
        FROM JoinRequest
        WHERE user_no = p_user_no AND bucket_id = p_bucket_id
    ) THEN
        INSERT INTO JoinRequest (user_no, bucket_id, confirmedYN, request_date)
        VALUES (p_user_no, p_bucket_id, 'n', p_request_date);
    END IF;

    -- 신청자 목록 출력
    SELECT 
        u.user_name AS '신청자 이름',
        jr.confirmedYN AS '허가여부',
        jr.request_date AS '신청일'
    FROM JoinRequest jr
    JOIN User u ON jr.user_no = u.user_no
    WHERE jr.bucket_id = p_bucket_id
    ORDER BY jr.request_date ASC;
END //

DELIMITER ;


-- 5번 사용자가 1번 버킷리스트 파티에  2024-08-01 12:00:00 기준으로 참여 신청
CALL RequestJoin(6, 1, '2024-08-02 11:00:00');





-- 참여 승인 및 거절 ----------------------------------------------------------
 
 
DROP PROCEDURE IF EXISTS HandleJoinRequest;

DELIMITER //

CREATE PROCEDURE HandleJoinRequest (
    IN p_request_no INT,
    IN p_confirmedYN CHAR(1)
)
BEGIN
    DECLARE v_user_no INT;
    DECLARE v_bucket_id INT;

    -- 1. 신청자의 user_no와 bucket_id 조회
    SELECT user_no, bucket_id
      INTO v_user_no, v_bucket_id
      FROM JoinRequest
     WHERE request_no = p_request_no;

    -- 2. 승인 여부 업데이트
    UPDATE JoinRequest
       SET confirmedYN = p_confirmedYN
     WHERE request_no = p_request_no;

    -- 3. 승인인 경우에만 Participant에 (중복 아닐 때만) 추가
    IF p_confirmedYN = 'y' THEN

        -- 이미 참여자 등록돼 있는지 확인
        IF NOT EXISTS (
            SELECT 1
              FROM Participant
             WHERE user_no = v_user_no AND bucket_id = v_bucket_id
        ) THEN
            -- 중복이 없으면 INSERT
            INSERT INTO Participant (join_name, join_limit, join_period, bucket_id, user_no)
            SELECT 
                v_join_name,
                10,
                NOW(),
                v_bucket_id,
                v_user_no
            FROM User u
            WHERE u.user_no = v_user_no;
        END IF;

    END IF;

    -- 결과 확인용
    SELECT DISTINCT
           join_name AS 참여자명
      FROM Participant 
     WHERE user_no = v_user_no ;

END //

DELIMITER ;


CALL HandleJoinRequest(1, 'y');






-- 참여자 관리 ----------------------------------------------------------


SELECT 
    p.join_name      AS 참여자명,
    p.user_no        AS 회원번호,
    p.join_period    AS 참여일자
FROM Participant p
WHERE p.bucket_id = 1   
ORDER BY p.join_period;

