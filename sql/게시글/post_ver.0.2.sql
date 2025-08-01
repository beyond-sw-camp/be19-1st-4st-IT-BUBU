-- ----------------------------------게시글---------------------------------------

-- 1. 모든 게시글을 조회한다. (게시글 제목으로 검색가능)
DELIMITER //
CREATE OR REPLACE PROCEDURE sp_get_all_posts(
		 IN p_title_keyword VARCHAR(255)
)
BEGIN			-- 조회한 목록의 순번 조회추가 (최근 작성일이 위로 가도록)
    SELECT
    	  ROW_NUMBER() OVER (ORDER BY P.board_date) AS '순번'	
      , P.board_no AS '게시글번호'
      , P.board_title AS '제목'
		, P.board_content AS '내용'
      , P.board_date AS '작성일시'
		, P.board_replyYN AS '댓글가능여부'
		, P.board_seq AS '조회수'
		, P.board_partYN AS '게시글번호'
		, C.category_name AS '게시글번호'
		, U.user_name AS '게시글작성자'
    FROM Post P
    JOIN Category C ON P.category_code = C.category_code
    JOIN User U ON P.user_no = U.user_no
    WHERE P.board_title LIKE CONCAT('%', p_title_keyword, '%')
    ORDER BY P.board_date DESC;
END //

DELIMITER ;

-- 모든 게시글 조회
CALL sp_get_all_posts('');

-- 게시글 제목으로 검색해서 조회	ex) '여행'
CALL sp_get_all_posts('여행');

-- ----------------------------------------------------------------------
-- 2. 게시글을 카테고리별로 조회한다 (카테고리 제목으로 검색 가능)
DELIMITER //
 
CREATE OR REPLACE PROCEDURE sp_get_posts_by_category(
    IN p_category_name VARCHAR(255)
)
BEGIN
    SELECT 
    	  ROW_NUMBER() OVER (ORDER BY P.board_date) AS '순번'
      , P.board_no AS '게시글번호'
      , P.board_title AS '제목'
      , P.board_content AS '내용'
      , P.board_date AS '작성일시'
      , C.category_name AS '카테고리명'
      , U.user_name AS '게시글작성자'
    FROM Post P
    JOIN Category C ON P.category_code = C.category_code
    JOIN User U ON P.user_no = U.user_no
    WHERE C.category_name = p_category_name
    ORDER BY P.board_date DESC;
END //
  DELIMITER ;

-- 게시글 카테고리으로 검색해서 조회	ex)'프로젝트'
CALL sp_get_posts_by_category('프로젝트');

-- --------------------------------------------------------------------
-- 3. 게시글을 작성한다
DELIMITER //

CREATE OR REPLACE PROCEDURE sp_create_post(
    IN p_title VARCHAR(255),
    IN p_content TEXT,
    IN p_replyYN CHAR(1),
    IN p_seq INT,
    IN p_partYN CHAR(1),
    IN p_category_code INT,
    IN p_user_no VARCHAR(255)
)
BEGIN												-- 게시글작성날짜는 당일날짜로 고정
    INSERT INTO Post (
        board_title
		, board_content
		, board_date
		, board_replyYN
		, board_seq
		, board_partYN
		, category_code
		, user_no
    ) VALUES (
        p_title
		  , p_content
		  , NOW()
		  , p_replyYN
		  , p_seq
		  , p_partYN
		  , p_category_code
		  , p_user_no
    );
END //
  DELIMITER ;

-- CALL('게시물제목', '내용', 댓글여부,조회수,참여여부,카테고리코드,유저넘버)
CALL sp_create_post(
    '여름 여행 후기2',
    '제주도 정말 좋았어요!!',
    'Y',
    1,
    'N',
    2,
    '1'
);

-- -------------------------------------------------------------------
-- 4. 게시글에 파일을 첨부한다
DELIMITER //

CREATE OR REPLACE PROCEDURE sp_attach_file(
	 IN p_file_number INT,
    IN p_file_content VARCHAR(255),
    IN p_file_location VARCHAR(255),
    IN p_board_no INT
)
BEGIN
    INSERT INTO Upload (
        file_number, file_content, file_location, board_no
    ) VALUES (
        p_file_number, p_file_content, p_file_location, p_board_no
    );
END //
DELIMITER ;

-- CALL('파일넘버', '파일내용', 파일위치,게시글넘버)
CALL sp_attach_file(32131,'소개 문서2', '/files/doc1.pdf', 11);

-- ---------------------------------------------------------------------
-- 5. 게시글을 수정한다
DELIMITER //

CREATE OR REPLACE PROCEDURE sp_update_post(
    IN p_board_no INT,
    IN p_title VARCHAR(100),
    IN p_content TEXT
)
BEGIN
    UPDATE Post
    SET board_title = p_title,
        board_content = p_content,
        board_date = NOW()
    WHERE board_no = p_board_no;
END //
DELIMITER ;

-- 사용 예: CALL sp_update_post(게시글번호, '수정된 제목', '수정된 내용');
CALL sp_update_post(5, '수정된 제목', '수정된 내용');
SELECT * FROM post;
-- ---------------------------------------------------------------------
-- 6. 게시글을 삭제한다
DELIMITER //
CREATE OR REPLACE PROCEDURE sp_delete_post(
    IN p_board_no INT
)
BEGIN
    DELETE FROM Comment WHERE board_no = p_board_no;
    DELETE FROM Upload WHERE board_no = p_board_no;
    DELETE FROM Report WHERE board_no = p_board_no;
    DELETE FROM Post WHERE board_no = p_board_no;
END //
DELIMITER ;

-- 사용 예: CALL sp_delete_post(삭제할 게시글번호);
CALL sp_delete_post(23);

-- ---------------------------------------------------------------------
-- 7. 게시글을 검색한다 (제목+내용)
DELIMITER //
CREATE OR REPLACE PROCEDURE sp_search_posts(
    IN p_keyword VARCHAR(255)
)
BEGIN
    SELECT
	     ROW_NUMBER() OVER (ORDER BY P.board_date) AS '순번'
		, P.board_no AS '게시글번호'
		, P.board_title AS '제목'
		, P.board_content AS '내용'
		, P.board_date AS '작성일시'
		, C.category_name AS '카테고리명'
		, U.user_name AS '작성자'
    FROM Post P
    JOIN Category C ON P.category_code = C.category_code
    JOIN User U ON P.user_no = U.user_no
    WHERE P.board_title LIKE CONCAT('%', p_keyword, '%')
       OR P.board_content LIKE CONCAT('%', p_keyword, '%')
    ORDER BY P.board_date DESC;
END //
DELIMITER ;
-- 사용 예: CALL sp_search_posts('새로');
CALL sp_search_posts('새로');
SELECT * FROM post;
-- ------------------------------------------------------------------
-- 8. 게시글 북마크 추가(기능삭제)
DELIMITER //
CREATE OR REPLACE PROCEDURE sp_add_bookmark(
    IN p_bookmark_no INT,
    IN p_user_no INT,
    IN p_board_no INT,
    IN p_bucket_id INT
)
BEGIN
    INSERT INTO BookMark (bookmark_no, user_no, board_no, bucket_id)
    VALUES (p_bookmark_no, p_user_no, p_board_no, p_bucket_id);
END //
DELIMITER ;
-- 사용 예: CALL sp_add_bookmark(1001, 1, 5, 3);
CALL sp_add_bookmark(1001, 1, 5, 3);

-- ----------------------------------------------------------------------
-- 9. 게시글 북마크 삭제(기능삭제)
DELIMITER //
CREATE OR REPLACE PROCEDURE sp_remove_bookmark(
    IN p_user_no INT,
    IN p_board_no INT
)
BEGIN
    DELETE FROM BookMark
    WHERE user_no = p_user_no AND board_no = p_board_no;
END //
DELIMITER ;
-- 사용 예: CALL sp_remove_bookmark(1, 5);

-- -------------------------------------------------------------------------
-- 10. 이용자별 게시글 신고조회(회원번호로 조회)
DELIMITER //

CREATE OR REPLACE PROCEDURE sp_get_reported_posts_by_user(
    IN p_user_no INT
)
BEGIN
    SELECT 
        ROW_NUMBER() OVER (ORDER BY P.board_date) AS '순번'
		, R.report_id AS '신고번호'
		, R.report_date AS '신고접수날짜'
		, RC.re_content AS '신고내용'
		, P.board_title AS '게시물제목'
		, P.board_content AS '게시물내용'
		, P.board_date AS '게시물작성일시'
		, U.user_name AS '신고자'
    FROM Report R
    JOIN ReportContent RC ON R.recon_no = RC.recon_no
    JOIN Post P ON R.board_no = P.board_no
    JOIN User U ON R.user_no = U.user_no
    WHERE (p_user_no = 0 OR R.user_no = p_user_no)
    ORDER BY R.report_date DESC;
END //

DELIMITER ;

-- 사용 예: CALL sp_get_reported_posts_by_user(전체조회시 0 or 회원번호(1~n) );
CALL sp_get_reported_posts_by_user(2);

-- ---------------------------------------------------------------------------
-- 11. 게시글 신고
DELIMITER //

CREATE OR REPLACE PROCEDURE sp_report_post_with_content(
    IN p_re_content VARCHAR(255),
    IN p_user_no INT,
    IN p_board_no INT
)
BEGIN
    DECLARE new_recon_no INT;

    -- 1. 신고내용 등록
    INSERT INTO ReportContent (re_content)
    VALUES (p_re_content);

    -- 2. 방금 등록된 신고내용 번호 얻기
    SET new_recon_no = LAST_INSERT_ID();

    -- 3. 게시글 신고 이력에 추가
    INSERT INTO Report (report_date, recon_no, user_no, board_no)
    VALUES (NOW(), new_recon_no, p_user_no, p_board_no);
END //

DELIMITER ;

-- 사용 예: CALL sp_get_reported_posts_by_user('신고내용', 회원번호,게시글번호);
CALL sp_report_post_with_content(
	  '기분상해죄 게시글입니다', 3, 4
);

-- ---------------------------------------------------------------------------------
-- 12. 게시글의 댓글 조회
DELIMITER //
CREATE OR REPLACE PROCEDURE sp_get_comments(
    IN p_board_no INT
)
BEGIN
     SELECT 
	  ROW_NUMBER() OVER (ORDER BY C.reg_date ASC) AS '순번'
   , C.comment_id AS '댓글ID'
	, C.comment_contents AS '댓글내용'
	, C.reg_date AS '작성일시'
	, U.user_name AS '댓글작성자'
    FROM Comment C
    JOIN User U ON C.user_no = U.user_no
    WHERE C.board_no = p_board_no
    ORDER BY C.reg_date ASC;
END //
DELIMITER ;

-- 사용 예: CALL sp_get_comments(댓글이 있는 게시글번호);
CALL sp_get_comments(2);

-- ----------------------------------------------------------------------
-- 13. 댓글 작성
DELIMITER //

CREATE OR REPLACE PROCEDURE sp_add_comment(
    IN p_board_no INT,
    IN p_contents TEXT,
    IN p_user_no INT
)
BEGIN
    INSERT INTO Comment (board_no, comment_contents, reg_date, user_no)
    VALUES (p_board_no, p_contents, NOW(), p_user_no);
END //

DELIMITER ;

-- 사용 예: CALL sp_add_comment(게시글번호, '댓글내용', 회원번호);
CALL sp_add_comment(2, '좋은 글 감사합니다람쥐!', 3);
SELECT * FROM comment;
-- ------------------------------------------------------------------------
-- 14. 댓글 삭제
DELIMITER //

CREATE OR REPLACE PROCEDURE sp_delete_comment(
    IN p_comment_id INT
)
BEGIN
    DELETE FROM Comment
    WHERE comment_id = p_comment_id;
END //

DELIMITER ;

-- 사용 예: CALL sp_delete_comment(삭제할댓글번호);
CALL sp_delete_comment(22);

-- -------------------------------------------------------------------------