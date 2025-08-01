-- 회원조회
SELECT
    user_no AS '회원번호'
  , user_id AS '회원ID'
  , user_pw AS '비밀번호'
  , user_name AS '이름'
  , user_gender AS '성별'
  , user_phone AS '전화번호'
  , user_img AS '프로필사진'
  , user_interest AS '개인취향'
  , user_withdrawal AS '탈퇴여부'
  , user_blacklistYN AS '블랙리스트여부'
   FROM user;
   
   
-- 회원가입            -- 회원 테이블에 회원 정보를 INSERT
INSERT INTO user (    
    user_no
  , user_id 
  , user_pw 
  , user_name 
  , user_gender 
  , user_phone 
  , user_img 
  , user_interest 
  , user_withdrawal
  , user_blacklistYN 
) VALUES (                   
    NULL	
  , 'snfnd123'
  , 'pqwfnd123'
  , '아무개'
  , 'M'
  , '010-3429-3333'
  , NULL
  , '클라이밍'
  , 'N'
  , 'N'
);

-- 로그인
SELECT
    user_id AS '회원ID'
  , user_name AS '이름'
FROM User
WHERE user_id = 'snfnd123'               -- 회원ID와 PW를 이용하여 로그인

  
-- 회원탈퇴
UPDATE user
    SET user_withdrawal = 'Y'            -- 회원ID를 이용하여 탈퇴여부를 'Y'로 변경
 WHERE user_id = 'userid1'; 
      

-- 회원정보수정
UPDATE user
    SET user_pw = 'abc456'               -- 회원ID를 이용하여 회원정보 수정
      , user_phone = '010-4533-3422'
      , user_interest = '등산'
 WHERE user_id = 'userid1';
 
-- 비밀번호찾기 
SELECT user_pw AS '비밀번호'
  FROM user
 WHERE user_id = 'userid1'               -- 회원ID, 이름, 전화번호를 이용하여 비밀번호 찾기
    AND user_name = '김민지'
    AND user_phone = '010-4533-3422';
    
-- 아이디찾기
SELECT user_id AS '회원ID'
  FROM user
 WHERE user_name = '김민지'               -- 회원 이름과 전화번호를 이용하여 ID찾기
    AND user_phone = '010-4533-3422';

-- 개인회원작성게시글조회
DELIMITER //

CREATE OR REPLACE PROCEDURE SearchPostsByTitle (
    IN p_user_id VARCHAR(255),       -- 검색 대상 회원 ID
    IN p_keyword VARCHAR(255)        -- 게시글 제목 키워드
)
BEGIN
    SELECT
        u.user_id          AS '회원ID'
		, u.user_name        AS '회원이름'
		, p.board_title      AS '제목'
		, p.board_content    AS '내용'
		, p.board_date       AS '작성일시'
		, c.category_name    AS '카테고리명'
    FROM Post p
    JOIN User u ON p.user_no = u.user_no
    JOIN Category c ON p.category_code = c.category_code
    WHERE u.user_id = p_user_id
      AND p.board_title LIKE CONCAT('%', p_keyword, '%')
    ORDER BY p.board_date DESC;
END //

DELIMITER ;


CALL SearchPostsByTitle('userid1', ' ');    -- ID가 userid1인 회원이 작성한 모든 게시글 조회


-- 개인회원작성댓글조회
DELIMITER //

CREATE OR REPLACE PROCEDURE GetUserComments (
    IN p_user_id VARCHAR(255)          -- 검색 대상 회원 ID
)
BEGIN
    SELECT
        u.user_id            AS '회원아이디'
		, u.user_name          AS '회원이름'
		, p.board_title        AS '게시글제목'
		, c.comment_contents   AS '댓글내용'
		, c.reg_date           AS '작성일시'

    FROM Comment c
    JOIN User u ON c.user_no = u.user_no
    JOIN Post p ON c.board_no = p.board_no
    WHERE u.user_id = p_user_id
    ORDER BY c.reg_date DESC;
END //

DELIMITER ;

CALL GetUserComments('userid1');       -- ID가 userid1인 회원이 작성한 댓글 조회

-- 작성버킷리스트조회
DELIMITER //

CREATE OR REPLACE PROCEDURE GetUserBucketList (
    IN p_user_id VARCHAR(255)          -- 검색 대상 회원 ID
)
BEGIN
    SELECT
        u.user_id            AS '회원아이디'
		, u.user_name          AS '회원이름'
		, b.bucket_title           AS '제목'
		, b.bucket_contents        AS '내용'
		, b.bucket_createdAt       AS '작성일자'
		, b.bucket_views           AS '조회수'
		, b.bucket_participants    AS '참여인원'
		, b.bucket_milestoneRate   AS '마일스톤 달성률'
		, b.bucket_rec             AS '추천수'
    FROM BucketList b
    JOIN User u ON b.user_no = u.user_no
    WHERE u.user_id = p_user_id
    ORDER BY b.bucket_createdAt DESC;
END //

DELIMITER ;

CALL GetUserBucketList('userid1');     -- ID가 userid1인 회원이 작성한 버킷리스트 조회

-- 개인회원북마크목록조회
DELIMITER //

CREATE OR REPLACE PROCEDURE GetUserBookmarks (
    IN p_user_id VARCHAR(255)         -- 검색 대상 회원 ID
)
BEGIN
    SELECT
        u.user_id                AS '회원아이디'
		, u.user_name              AS '회원이름'
		, bm.bookmark_no           AS '북마크 번호'
		, b.bucket_title           AS '제목'
		, b.bucket_contents        AS '내용'
		, b.bucket_createdAt       AS '작성일자'
		, b.bucket_views           AS '조회수'
		, b.bucket_milestoneRate   AS '마일스톤 달성률'
		, b.bucket_rec             AS '추천수'
    FROM BookMark bm
    JOIN User u ON bm.user_no = u.user_no
    JOIN BucketList b ON bm.bucket_id = b.bucket_id
    WHERE u.user_id = p_user_id;
END //

DELIMITER ;



CALL GetUserBookmarks('userid1');    -- ID가 userid1인 회원의 북마크 목록 조회
 
-- 북마크목록삭제
DELIMITER //

CREATE OR REPLACE PROCEDURE DeleteBookmarkSecure (
    IN p_bookmark_no INT                 -- 북마크 번호
  , IN p_user_id VARCHAR(255)            -- 검색 대상 회원 ID
)
BEGIN
    DELETE FROM BookMark
    WHERE bookmark_no = p_bookmark_no
      AND user_no = (
          SELECT user_no
          FROM User
          WHERE user_id = p_user_id
          LIMIT 1
      );
END //

DELIMITER ;


CALL DeleteBookmarkSecure(3, 'userid1');      -- 삭제하고 싶은 북마크 번호와 회원 ID를 이용하여 북마크삭제



-- 개인회원친구목록조회
DELIMITER //

CREATE OR REPLACE PROCEDURE GetUserFriends (
    IN p_user_id VARCHAR(255)           -- 검색 대상 회원 ID
)
BEGIN
    SELECT
        u.user_id           AS '회원아이디'
		, u.user_name         AS '회원이름'
		, f.friend_name       AS '친구이름'
		, f.friend_date       AS '친구등록일'
    FROM Friend f
    JOIN User u ON f.user_no = u.user_no
    WHERE u.user_id = p_user_id
    ORDER BY f.friend_date DESC;
END //

DELIMITER ;


CALL GetUserFriends('userid1');        -- ID가 userid1인 회원의 친구목록 조회

-- 개인회원버킷신청목록조회
DELIMITER //

CREATE OR REPLACE PROCEDURE GetJoinRequestsByUserId (
    IN p_user_id VARCHAR(255)          -- 검색 대상 회원 ID
)
BEGIN
    SELECT
        bl.bucket_createdAt AS '작성일자'
		, jr.request_date AS '참여신청일'
		, bl.bucket_title AS '제목'
		, bl.bucket_contents AS '내용'
		, bl.bucket_views AS '조회수'
		, bl.bucket_participants AS '참여인원수'
		, bl.bucket_milestoneRate AS '마일스톤 달성률'
		, bl.bucket_rec AS '추천수'
		, jr.confirmedYN AS '승인여부'
		, owner.user_name AS '작성자'
    FROM JoinRequest jr
    JOIN BucketList bl ON jr.bucket_id = bl.bucket_id
    JOIN User req ON jr.user_no = req.user_no
    JOIN User owner ON bl.user_no = owner.user_no
    WHERE req.user_id = p_user_id
    ORDER BY jr.request_date DESC;
END //

DELIMITER ;


CALL GetJoinRequestsByUserId('userid3');       -- ID가 userid3인 회원의 버킷신청목록 조회

-- 특정회원의개인일정조회
DELIMITER //

CREATE OR REPLACE PROCEDURE GetUserSchedule (
    IN p_user_id VARCHAR(255)            -- 검색 대상 회원 ID
)
BEGIN
    SELECT
        u.user_id             AS '회원아이디'
		, u.user_name           AS '회원이름'
		, s.schedule_title      AS '일정제목'
		, s.schedule_contents   AS '일정내용'
		, s.schedule_startdate  AS '시작일자'
		, s.schedule_enddate    AS '종료일자'

    FROM Schedule s
    JOIN User u ON s.user_no = u.user_no
    WHERE u.user_id = p_user_id
    ORDER BY s.schedule_startdate DESC;
END //

DELIMITER ;


CALL GetUserSchedule('userid1');      -- ID가 userid1인 회원의 개인 일정 조회


-- 신고내역확인
DELIMITER //

CREATE OR REPLACE PROCEDURE GetUserReports (
    IN p_user_id VARCHAR(255)            -- 검색 대상 회원 ID
)
BEGIN
    SELECT
        u.user_id         AS '신고자아이디'
		, u.user_name       AS '신고자이름'
		, r.report_date     AS '신고접수날짜'
		, rc.re_content     AS '신고사유'
		, p.board_title     AS '게시글제목'
		, p.board_date      AS '작성일시'
    FROM Report r
    JOIN ReportContent rc ON r.recon_no = rc.recon_no
    JOIN Post p ON r.board_no = p.board_no
    JOIN User u ON r.user_no = u.user_no
    WHERE u.user_id = p_user_id
    ORDER BY r.report_date DESC;
END //

DELIMITER ;


CALL GetUserReports('userid1');      -- ID가 userid1인 회원의 신고 내역 확인

-- 회원블랙리스트조회
DELIMITER //

CREATE OR REPLACE PROCEDURE CheckUserBlacklist (
    IN p_user_id VARCHAR(255)          -- 검색 대상 회원 ID
)
BEGIN
    SELECT
        user_id AS '회원ID'
		, user_name AS '이름'
		, user_blacklistYN AS '블랙리스트여부'
    FROM User
    WHERE user_id = p_user_id;
END //

DELIMITER ;

CALL CheckUserBlacklist('userid1');       -- ID가 userid1인 회원의 블랙리스트 여부 확인

-- 회원블랙리스트수정
UPDATE User
SET user_blacklistYN = 'Y'      -- 회원ID를 이용하여 블랙리스트정보 'N' -> 'Y'수정
WHERE user_id = 'userid1';


