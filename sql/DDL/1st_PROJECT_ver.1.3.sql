-- 테이블 삭제
DROP TABLE if EXISTS recommend CASCADE;
DROP TABLE IF EXISTS Report CASCADE;
DROP TABLE IF EXISTS Push CASCADE;
DROP TABLE IF EXISTS BucketListComment CASCADE;
DROP TABLE IF EXISTS MileStone CASCADE;
DROP TABLE IF EXISTS BookMark CASCADE;
DROP TABLE IF EXISTS Comment CASCADE;
DROP TABLE IF EXISTS Upload CASCADE;
DROP TABLE IF EXISTS JoinRequest CASCADE;
DROP TABLE IF EXISTS Participant CASCADE;
DROP TABLE IF EXISTS Post CASCADE;
DROP TABLE IF EXISTS goalshared CASCADE;
DROP TABLE IF EXISTS Friend CASCADE;
DROP TABLE IF EXISTS BucketList CASCADE;
DROP TABLE IF EXISTS Schedule CASCADE;
DROP TABLE IF EXISTS ReportContent CASCADE;
DROP TABLE IF EXISTS Category CASCADE;
DROP TABLE IF EXISTS User CASCADE;

-- 테이블 생성
CREATE TABLE IF NOT EXISTS User  (
	 user_no 	INT	NOT NULL AUTO_INCREMENT,
	 user_id 	VARCHAR(255)	NOT NULL,
	 user_pw 	VARCHAR(255)	NOT NULL,
	 user_name 	VARCHAR(255)	NOT NULL,
	 user_gender 	CHAR(1)	NOT NULL,
	 user_phone 	VARCHAR(255)	NOT NULL,
	 user_img 	TEXT	NULL,
	 user_interest 	VARCHAR(255)	NULL,
	 user_withdrawal 	CHAR(1)	NOT NULL DEFAULT 'n' COMMENT '탈퇴여부' CHECK(user_withdrawal IN ('y', 'n')),
	 user_blacklistYN 	CHAR(1)	NOT NULL DEFAULT 'n' COMMENT '블랙리스트여부' CHECK(user_blacklistYN IN ('y', 'n')),
	 CONSTRAINT  PK_USER  PRIMARY KEY (user_no),
	 CONSTRAINT UC_USER_ID UNIQUE (user_id),
	 CONSTRAINT UC_USER_PHONE UNIQUE (user_phone)
) ENGINE=INNODB comment '회원';

CREATE TABLE IF NOT EXISTS Category  (
	 category_code INT NOT NULL,
	 category_name VARCHAR(255) NOT NULL,
	 CONSTRAINT  PK_CATEGORY  PRIMARY KEY (category_code)
) ENGINE=INNODB comment '카테고리';

CREATE TABLE if NOT EXISTS Friend  (
	 friend_no INT NOT NULL AUTO_INCREMENT,
	 friend_name VARCHAR(255) NOT NULL,
	 friend_date DATETIME	NOT NULL DEFAULT NOW(),
	 user_no INT NOT NULL,
	 CONSTRAINT  PK_FRIEND  PRIMARY KEY (friend_no),
	 CONSTRAINT  FK_FRIEND_USER  FOREIGN KEY (user_no) REFERENCES User(user_no)
) ENGINE=INNODB COMMENT '친구';

CREATE TABLE IF NOT EXISTS Post  (
	 board_no 	INT	NOT NULL AUTO_INCREMENT,
	 board_title 	varchar(255)	NULL,
	 board_content 	varchar(255)	NULL,
	 board_date 	DATETIME	NOT NULL DEFAULT NOW(),
	 board_replyYN 	CHAR(1) NOT NULL DEFAULT 'n' COMMENT '댓글여부' CHECK(board_replyYN IN ('y', 'n')),
	 board_seq 	INT	NOT NULL DEFAULT 0,
	 board_partYN 	CHAR(1)	NOT NULL DEFAULT 'n' COMMENT '참여자모집여부' CHECK(board_partYN IN ('y', 'n')),
	 category_code 	INT	NOT NULL,
	 user_no 	INT	NOT NULL,
	 CONSTRAINT PK_POST PRIMARY KEY (board_no),
	 CONSTRAINT FK_POST_CATEGORY FOREIGN KEY (category_code) REFERENCES Category(category_code),
	 CONSTRAINT FK_POST_USER FOREIGN KEY (user_no) REFERENCES user(user_no)
) ENGINE=INNODB COMMENT '게시글';

CREATE TABLE IF NOT EXISTS BucketList  (
    bucket_id    INT NOT NULL AUTO_INCREMENT,
    bucket_title    varchar(255)   NOT NULL,
    bucket_contents    TEXT   NOT NULL,
    bucket_createdAt    DATETIME   NOT NULL,
    bucket_views    INT NOT NULL DEFAULT 0,
    bucket_participants    INT   NULL,
    bucket_milestoneRate    INT   NULL,
    bucket_rec    INT    NULL DEFAULT 0,
    user_no    INT   NOT NULL,
    CONSTRAINT  PK_BUCKETLIST  PRIMARY KEY (bucket_id),
    CONSTRAINT FK_BucketList_User FOREIGN KEY (user_no) REFERENCES user(user_no)
) ENGINE=INNODB comment '버킷리스트';


CREATE TABLE if NOT EXISTS Goalshared (
   friend_no 	INT  NOT NULL,
	bucket_id   INT  NOT NULL, 
	shared_status ENUM('WAITING', 'ACCEPTED', 'REJECTED') NOT NULL DEFAULT 'WAITING'
      COMMENT '공유 요청 상태: 대기, 수락, 거절',
   CONSTRAINT PK_GOALSHARED PRIMARY KEY (friend_no, bucket_id),
	CONSTRAINT FK_GOALSHARED_FRIEND FOREIGN KEY (friend_no) REFERENCES  Friend(friend_no),
	CONSTRAINT FK_GOALSHARED_BUCKET FOREIGN KEY (bucket_id) REFERENCES BucketList(bucket_id) ON DELETE CASCADE
) ENGINE=INNODB COMMENT '친구와공유한목표';

CREATE TABLE IF NOT EXISTS ReportContent  (
	 recon_no 	INT	NOT NULL AUTO_INCREMENT,
	 re_content 	varchar(255)	NULL,
	 CONSTRAINT  PK_REPORTCONTENT  PRIMARY KEY (recon_no)
) ENGINE=INNODB COMMENT '신고내용';

CREATE TABLE IF NOT EXISTS Schedule  (
	 schedule_no 	INT	NOT NULL AUTO_INCREMENT,
	 schedule_title 	varchar(255)	NOT NULL,
	 schedule_contents 	TEXT	NOT NULL,
	 schedule_startdate 	DATETIME	NULL,
	 schedule_enddate 	DATETIME	NULL,
	 user_no 	INT	NOT NULL,
	 CONSTRAINT  PK_SCHEDULE  PRIMARY KEY (schedule_no),
	 CONSTRAINT FK_Schedule_User FOREIGN KEY (user_no) REFERENCES user(user_no)
) ENGINE=INNODB COMMENT '개인일정';

CREATE TABLE IF NOT EXISTS Participant  (
	 join_no 	INT	NOT NULL AUTO_INCREMENT ,
	 join_name 	VARCHAR(255)	NULL,
	 join_limit 	INT	NULL,
	 join_period 	DATETIME	NULL,
	 join_title 	varchar(255)	NULL,
	 join_contents 	TEXT	NULL,
	 bucket_id 	INT	NOT NULL,
	 user_no 	INT	NOT NULL,
	 CONSTRAINT  PK_PARTICIPANT  PRIMARY KEY (join_no),
	 CONSTRAINT  FK_PARTICIPANT_BUCKET FOREIGN KEY (bucket_id) REFERENCES bucketlist(bucket_id),
	 CONSTRAINT  FK_PARTICIPANT_USER FOREIGN KEY (user_no) REFERENCES User(user_no)
) ENGINE=INNODB COMMENT '참여자';


CREATE TABLE IF NOT EXISTS JoinRequest (
   request_no   INT NOT NULL AUTO_INCREMENT,
   user_no      INT NOT NULL, 
   bucket_id    INT NOT NULL, 
   confirmedYN CHAR(1) NOT NULL DEFAULT 'n' COMMENT '승인여부' CHECK(confirmedYN IN ('y', 'n')),
   request_date DATETIME DEFAULT CURRENT_TIMESTAMP,
   CONSTRAINT  PK_JOINREQUEST        PRIMARY KEY (request_no),
   CONSTRAINT  FK_JOINREQUEST_USER   FOREIGN KEY (user_no)   REFERENCES USER(user_no),
   CONSTRAINT  FK_JOINREQUEST_BUCKET FOREIGN KEY (bucket_id) REFERENCES bucketlist(bucket_id) 
) ENGINE=INNODB COMMENT '참여신청';


CREATE TABLE IF NOT EXISTS Comment  (
	 comment_id 	INT	NOT NULL AUTO_INCREMENT,
	 board_no 	INT	NOT NULL,
	 comment_contents 	TEXT	NOT NULL,
	 reg_date 	DATETIME	NOT NULL DEFAULT NOW(),
	 user_no 	INT	NOT NULL,
	 CONSTRAINT PK_COMMENT  PRIMARY KEY (comment_id),
	 CONSTRAINT FK_Comment_Post FOREIGN KEY (board_no) REFERENCES Post(board_no),
	 CONSTRAINT FK_Comment_User FOREIGN KEY (user_no) REFERENCES user(user_no)
) ENGINE=INNODB COMMENT '게시물댓글';

CREATE TABLE IF NOT EXISTS upload  (
	 file_number 	INT	NOT NULL,
	 file_content 	varchar(255)	NULL,
	 file_location 	VARCHAR(255)	NULL,
	 board_no 	INT	NOT NULL,
	 CONSTRAINT  PK_UPLOAD  PRIMARY KEY (file_number),
	 CONSTRAINT  FK_Upload_Post FOREIGN KEY(board_no) REFERENCES post(board_no)
) ENGINE=INNODB COMMENT '파일업로드';

CREATE TABLE IF NOT EXISTS BookMark  (
	 bookmark_no INT NOT NULL AUTO_INCREMENT,
	 bucket_id INT NOT NULL,
	 user_no  INT NOT NULL,
	 CONSTRAINT  PK_BOOKMARK  PRIMARY KEY (bookmark_no),
	 CONSTRAINT FK_BookMark_BucketList FOREIGN KEY (bucket_id) REFERENCES BucketList(bucket_id),
	 CONSTRAINT FK_BookMark_User FOREIGN KEY (user_no) REFERENCES user(user_no)
) ENGINE=INNODB comment '북마크';

CREATE TABLE IF NOT EXISTS BucketListComment  (
    bcomment_id INT NOT NULL AUTO_INCREMENT,
    bucket_comment TEXT NOT NULL,
    bcomment_date DATETIME NOT NULL DEFAULT NOW(),
    bucket_id INT NOT NULL,
    join_no INT NOT NULL,
    user_no INT NOT NULL,
    CONSTRAINT  PK_BUCKETLISTCOMMENT  PRIMARY KEY (bcomment_id),
    CONSTRAINT FK_BucketListComment_BucketList FOREIGN KEY (bucket_id) REFERENCES bucketlist(bucket_id),
    CONSTRAINT FK_BucketListComment_Participant FOREIGN KEY (join_no) REFERENCES Participant(join_no),
    CONSTRAINT FK_BucketListComment_User FOREIGN KEY (user_no) REFERENCES user(user_no)
) ENGINE=INNODB COMMENT '버킷리스트댓글';

CREATE TABLE IF NOT EXISTS Report  (
	 report_id INT NOT NULL AUTO_INCREMENT,
	 report_date DATETIME	NOT NULL DEFAULT NOW(),
	 recon_no INT NOT NULL,
	 user_no INT NOT NULL,
	 board_no INT NOT NULL,
	 CONSTRAINT PK_REPORT  PRIMARY KEY (report_id),
	 CONSTRAINT FK_REPORT_ReportContent  FOREIGN KEY (recon_no) REFERENCES ReportContent(recon_no),
	 CONSTRAINT FK_REPORT_USER  FOREIGN KEY (user_no) REFERENCES User(user_no),	 
	 CONSTRAINT FK_REPORT_post  FOREIGN KEY (board_no) REFERENCES Post(board_no)	 	 
) ENGINE=INNODB COMMENT '게시글신고이력';

CREATE TABLE IF NOT EXISTS Push  (
	 rec_no INT NOT NULL AUTO_INCREMENT,
	 user_no INT NOT NULL,
	 board_no INT NOT NULL,
	 CONSTRAINT  PK_PUSH  PRIMARY KEY (rec_no),
	 CONSTRAINT  FK_PUSH_user  FOREIGN KEY (user_no) REFERENCES User(user_no),
	 CONSTRAINT  FK_PUSH_post  FOREIGN KEY (board_no) REFERENCES Post(board_no)
) ENGINE=INNODB COMMENT '회원별추천';

CREATE TABLE IF NOT EXISTS MileStone  (
    milestone_id INT NOT NULL AUTO_INCREMENT,
    milestone_title varchar(255) NOT NULL,
    milestone_contents TEXT NOT NULL,
    milestone_date DATETIME NOT NULL DEFAULT 0,
    milestone_end_date DATETIME,
    milestone_progress INT NOT NULL DEFAULT 0,
    bucket_id INT NOT NULL,
    CONSTRAINT PK_MILESTONE  PRIMARY KEY (milestone_id),
    CONSTRAINT FK_MileStone_BucketList FOREIGN KEY (bucket_id) REFERENCES bucketlist(bucket_id)
) ENGINE=INNODB COMMENT '마일스톤';

CREATE TABLE IF NOT EXISTS Recommend (
    rec_no INT NOT NULL AUTO_INCREMENT,
    user_no INT NOT NULL,
    bucket_id INT NOT NULL,
    CONSTRAINT PK_RECOMMEND PRIMARY KEY (rec_no),
    CONSTRAINT FK_Recommend_User FOREIGN KEY (user_no) REFERENCES user(user_no),
    CONSTRAINT FK_Recommend_Bucket FOREIGN KEY (bucket_id) REFERENCES BucketList(bucket_id),
    CONSTRAINT UC_Recommend_Unique UNIQUE (user_no, bucket_id)  -- 중복 추천 방지
) ENGINE=INNODB COMMENT '회원별 추천 기록';


-- -----------------------------------------------------------------------------------------------------
-- 데이터 삽입

-- User 테이블에 데이터 삽입  
INSERT INTO User (user_no, user_id, user_pw, user_name, user_gender, user_phone, user_img, user_interest, user_withdrawal, user_blacklistYN)
VALUES
(1, 'userid1', 'pw1234', '김민지', 'F', '010-1234-5678', NULL, '여행', 'N', 'N'),
(2, 'userid2', 'pass5678', '이준호', 'M', '010-2345-6789', NULL, '운동', 'N', 'N'),
(3, 'userid3', 'abc123', '박지후', 'F', '010-3456-7890', NULL, '요리', 'N', 'Y'),
(4, 'userid4', 'securepw', '최유리', 'F', '010-4567-8901', NULL, '독서', 'Y', 'N'),
(5, 'userid5', 'mypw01', '정하늘', 'M', '010-5678-9012', NULL, '영화감상', 'N', 'N'),
(6, 'userid6', 'loveu22', '강서윤', 'F', '010-6789-0123', NULL, '그림', 'N', 'N'),
(7, 'userid7', 'pw777', '오지훈', 'M', '010-7890-1234', NULL, '등산', 'N', 'N'),
(8, 'userid8', 'passworld', '윤소희', 'F', '010-8901-2345', NULL, '맛집탐방', 'N', 'N'),
(9, 'userid9', 'pword123', '배도현', 'M', '010-9012-3456', NULL, '사진', 'Y', 'Y'),
(10, 'userid10', 'pw2025', '임지민', 'F', '010-9123-4567', NULL, '명상', 'N', 'N'),
(11, 'userid11', 'pwpwpw', '고승민', 'M', '010-1111-2222', NULL, '보드게임', 'N', 'Y'),
(12, 'userid12', 'codepass', '홍서진', 'F', '010-3333-4444', NULL, '코딩', 'N', 'N'),
(13, 'userid13', 'funlife1', '서하은', 'F', '010-4444-5555', NULL, '산책', 'N', 'N'),
(14, 'userid14', 'moviebuff', '남지호', 'M', '010-5555-6666', NULL, '영화', 'N', 'N'),
(15, 'userid15', 'mypasswd', '유하림', 'F', '010-6666-7777', NULL, '베이킹', 'N', 'N'),
(16, 'userid16', 'myfavpw', '문하진', 'F', '010-7777-8888', NULL, '디자인', 'Y', 'N'),
(17, 'userid17', 'hiking4', '정시우', 'M', '010-8888-9999', NULL, '등산', 'N', 'N'),
(18, 'userid18', 'pw54321', '노윤재', 'M', '010-9999-0000', NULL, '기타연주', 'N', 'Y'),
(19, 'userid19', 'secretpw', '안서영', 'F', '010-1212-3434', NULL, '플로리스트', 'N', 'N'),
(20, 'userid20', 'pwadmin1', '관리자', 'M', '010-1313-4545', NULL, '시스템관리', 'N', 'N');

-- Category 테이블에 데이터 삽입
INSERT INTO Category (category_code, category_name)
VALUES
  (1, '일반'),
  (2, '여행'),
  (3, '운동'),
  (4, '프로젝트'),
  (5, '문화'),
  (6, '독서'),
  (7, '봉사'),
  (8, '취미'),
  (9, '건강'),
  (10, '교육');
  
-- ReportContent 테이블에 데이터 삽입
INSERT INTO ReportContent (recon_no, re_content)
VALUES
  (1, '부적절한 게시물'),
  (2, '욕설 및 비방'),
  (3, '저작권 침해'),
  (4, '스포일러 포함'),
  (5, '광고성 게시물'),
  (6, '개인정보 노출'),
  (7, '불법적 내용'),
  (8, '혐오 표현'),
  (9, '허위 정보'),
  (10, '음란물 포함'),
  (11, '폭력적 내용'),
  (12, '차별적 내용'),
  (13, '윤리 위반'),
  (14, '스팸 게시물'),
  (15, '부적절한 언어 사용'),
  (16, '저작권 침해 의심'),
  (17, '명예 훼손'),
  (18, '불건전한 내용'),
  (19, '정치적 편향성'),
  (20, '기타 문제 사항');
  
-- Schedule 테이블에 데이터 삽입
INSERT INTO Schedule (schedule_no, schedule_title, schedule_contents, schedule_startdate, schedule_enddate, user_no)
VALUES
  (1, '회의', '월례 회의 진행', '2023-05-01 10:00:00', '2023-05-01 12:00:00', 1),
  (2, '생일 파티', '친구 생일 축하 파티', '2023-06-15 19:00:00', '2023-06-15 22:00:00', 2),
  (3, '운동', '주 3회 헬스장 방문', '2023-04-01 07:00:00', '2023-06-30 08:00:00', 3),
  (4, '프로젝트 회의', '프로젝트 진행 상황 점검', '2023-07-01 14:00:00', '2023-07-01 16:00:00', 1),
  (5, '여행 계획', '제주도 여행 계획 수립', '2023-08-01 20:00:00', '2023-08-01 22:00:00', 2),
  (6, '운동 클래스', '필라테스 수업 참여', '2023-09-01 09:00:00', '2023-09-01 10:00:00', 3),
  (7, '세미나 참석', '신기술 세미나 참석', '2023-10-01 13:30:00', '2023-10-01 17:30:00', 1),
  (8, '영화 관람', '친구들과 영화 관람', '2023-11-01 19:00:00', '2023-11-01 21:30:00', 2),
  (9, '요리 수업', '건강한 요리 수업 참여', '2023-12-01 18:30:00', '2023-12-01 20:30:00', 3),
  (10, '송년회', '회사 송년회 참석', '2023-12-31 19:00:00', '2023-12-31 22:00:00', 1),
  (11, '새해 계획', '새해 계획 수립', '2024-01-01 10:00:00', '2024-01-01 12:00:00', 4),
  (12, '등산', '주말 등산 모임', '2024-02-01 08:00:00', '2024-02-01 13:00:00', 3),
  (13, '문화 행사', '지역 문화 행사 참여', '2024-03-01 15:00:00', '2024-03-01 18:00:00', 1),
  (14, '독서 모임', '책 읽기 모임 진행', '2024-04-01 19:30:00', '2024-04-01 21:30:00', 2),
  (15, '자원봉사', '지역 봉사 활동 참여', '2024-05-01 09:00:00', '2024-05-01 12:00:00', 6),
  (16, '취미 활동', '취미 활동 시간 가지기', '2024-06-01 14:00:00', '2024-06-01 16:00:00', 1),
  (17, '여행 준비', '여름 휴가 여행 준비', '2024-07-01 20:00:00', '2024-07-01 22:00:00', 2),
  (18, '건강 검진', '정기 건강 검진 받기', '2024-08-01 09:00:00', '2024-08-01 10:30:00', 10),
  (19, '동호회 모임', '취미 동호회 모임 참여', '2024-09-01 19:00:00', '2024-09-01 21:00:00', 1),
  (20, '교육 수강', '새로운 기술 교육 수강', '2024-10-01 14:00:00', '2024-10-01 17:00:00', 12);

-- BucketList 테이블에 데이터 삽입  
INSERT INTO BucketList (
  bucket_id, bucket_title, bucket_contents, bucket_createdAt,
  bucket_views, bucket_participants, bucket_milestoneRate, bucket_rec, user_no
) VALUES
(1, '세계일주', '여러 나라를 여행하며 다양한 문화를 경험하고 싶다.', '2025-04-01 10:00:00', 132, 5, 40, 22, 1),
(2, '매일 운동 30분', '건강한 습관을 만들기 위해 매일 꾸준히 운동하기.', '2025-04-02 09:30:00', 80, 2, 70, 10, 1),
(3, '프랑스어 배우기', 'DELF B1 자격증을 목표로 프랑스어 공부 시작!', '2025-04-03 14:20:00', 145, 3, 20, 18, 2),
(4, '일기 1년 쓰기', '매일 하루를 돌아보는 시간 갖기.', '2025-04-04 20:00:00', 67, 2, 10, 6, 2),
(5, '혼자 영화관 가기', '자기만의 시간 즐기기! 혼영 도전!', '2025-04-05 18:30:00', 34, 1, 100, 2, 3),
(6, '한라산 등반', '한라산 정상에서 일출 보기!', '2025-04-07 08:45:00', 120, 4, 60, 11, 3),
(7, '사진전 열기', '내가 찍은 사진으로 전시회를 여는 게 꿈이야.', '2025-04-09 13:10:00', 210, 7, 50, 25, 4),
(8, '요가 자격증 따기', '요가 지도자 과정 수료하기.', '2025-04-11 15:40:00', 76, 2, 30, 7, 4),
(9, '수영 마스터하기', '자유형부터 접영까지 완벽하게 익히기.', '2025-04-13 10:20:00', 94, 3, 45, 9, 5),
(10, '뮤지컬 관람 10개', '올해 안에 10편의 뮤지컬 보기!', '2025-04-15 16:00:00', 52, 1, 80, 5, 5),
(11, '자기계발서 50권 읽기', '성장을 위한 독서 기록 남기기.', '2025-04-18 11:00:00', 88, 3, 20, 6, 6),
(12, '혼자 해외여행', '누구의 도움 없이 혼자 준비하고 떠나는 해외여행!', '2025-04-20 14:20:00', 162, 4, 60, 20, 6),
(13, '다이어트 10kg 감량', '체지방 감량과 근육 증가를 목표로 건강하게 다이어트하기.', '2025-04-22 07:30:00', 103, 2, 35, 14, 7),
(14, '하루 1만 보 걷기', '꾸준히 걷는 습관을 들이자!', '2025-04-23 17:45:00', 47, 2, 90, 4, 7),
(15, '캘리그라피 배우기', '글씨에 감성을 담아보자.', '2025-04-25 12:10:00', 61, 2, 50, 8, 8),
(16, '기타 배우기', '좋아하는 곡을 직접 연주하는 게 목표.', '2025-04-27 18:00:00', 84, 3, 40, 12, 8),
(17, '자격증 3개 취득', '올해 안에 3개의 자격증 취득하기!', '2025-04-29 13:00:00', 190, 4, 65, 19, 9),
(18, '매일 감사일기 쓰기', '작은 행복에 감사하는 마음을 키우자.', '2025-05-01 09:10:00', 73, 2, 80, 7, 9),
(19, '부모님과 여행가기', '가족 여행을 계획하고 추억 만들기.', '2025-05-03 16:30:00', 138, 3, 100, 17, 10),
(20, '마라톤 완주', '하프 마라톤부터 풀코스까지 도전!', '2025-05-05 10:50:00', 204, 5, 30, 21, 10);

-- Friend 테이블에 데이터 삽입
INSERT INTO Friend (friend_no, friend_name, friend_date, user_no) 
VALUES
(1, '지수', '2025-05-01 12:00:00', 1),
(2, '민재', '2025-05-03 15:30:00', 1),
(3, '서현', '2025-05-05 11:20:00', 2),
(4, '유진', '2025-05-07 10:00:00', 2),
(5, '정후', '2025-05-10 09:10:00', 3),
(6, '하늘', '2025-05-12 13:40:00', 3),
(7, '지민', '2025-05-15 16:00:00', 4),
(8, '은비', '2025-05-16 17:20:00', 4),
(9, '태훈', '2025-05-20 14:00:00', 5),
(10, '유나', '2025-05-21 09:30:00', 5),
(11, '시우', '2025-05-25 12:10:00', 6),
(12, '다은', '2025-05-27 10:45:00', 6),
(13, '도윤', '2025-05-29 08:50:00', 7),
(14, '하람', '2025-06-01 14:20:00', 7),
(15, '서준', '2025-06-02 13:00:00', 8),
(16, '예린', '2025-06-04 10:00:00', 8),
(17, '지한', '2025-06-07 11:30:00', 9),
(18, '하영', '2025-06-09 09:15:00', 9),
(19, '민서', '2025-06-11 16:40:00', 10),
(20, '정민', '2025-06-13 17:50:00', 10);

-- Goalshared 테이블에 데이터 삽입
INSERT INTO Goalshared (friend_no, bucket_id, shared_status)
VALUES
(1, 18, 'ACCEPTED'), (2, 12, 'WAITING'), (3, 16, 'REJECTED'), (4, 19, 'WAITING'),
(12, 9, 'ACCEPTED'), (10, 2, 'ACCEPTED'), (7, 3, 'WAITING'), (14, 4, 'REJECTED'),
(11, 5, 'REJECTED'), (19, 15, 'ACCEPTED'), (1, 7, 'ACCEPTED'), (1, 20, 'ACCEPTED'),
(5, 11, 'WAITING'), (18, 13, 'WAITING'), (6, 5, 'REJECTED'), (1, 14, 'ACCEPTED'),
(20, 8, 'WAITING'), (9, 6, 'ACCEPTED'), (15, 4, 'WAITING'), (8, 17, 'ACCEPTED');

-- Post 테이블에 데이터 삽입
INSERT INTO Post (board_no, board_title, board_content, board_date, board_replyYN, board_seq, board_partYN, category_code, user_no)
VALUES
  (1, '회사 소식', '새로운 프로젝트 시작', '2023-05-01 10:30:00', 'Y', 1, 'Y', 4, 1),
  (2, '여행 후기', '제주도 여행 다녀왔어요', '2023-06-15 20:00:00', 'Y', 1, 'Y', 2, 2),
  (3, '운동 일지', '주 3회 헬스장 다녀왔습니다', '2023-04-10 08:15:00', 'Y', 1, 'Y', 3, 3),
  (4, '프로젝트 회의록', '프로젝트 진행 상황 공유', '2023-07-01 14:30:00', 'Y', 1, 'Y', 4, 1),
  (5, '여행 계획', '제주도 여행 계획 수립', '2023-08-01 20:30:00', 'Y', 1, 'Y', 2, 2),
  (6, '운동 후기', '필라테스 수업 참여했어요', '2023-09-01 09:15:00', 'Y', 1, 'Y', 3, 3),
  (7, '세미나 후기', '신기술 세미나 참석했습니다', '2023-10-01 13:45:00', 'Y', 1, 'Y', 10, 1),
  (8, '영화 관람 후기', '친구들과 영화 관람했어요', '2023-11-01 19:15:00', 'Y', 1, 'Y', 5, 2),
  (9, '요리 후기', '건강한 요리 수업 참여했어요', '2023-12-01 18:45:00', 'Y', 1, 'Y', 9, 3),
  (10, '송년회 후기', '회사 송년회 참석했습니다', '2023-12-31 19:15:00', 'Y', 1, 'Y', 4, 1),
  (11, '새해 계획', '새해 계획 수립했어요', '2024-01-01 10:30:00', 'Y', 1, 'Y', 8, 2),
  (12, '등산 후기', '주말 등산 모임 다녀왔습니다', '2024-02-01 08:15:00', 'Y', 1, 'Y', 3, 3),
  (13, '문화 행사 후기', '지역 문화 행사 참여했어요', '2024-03-01 15:30:00', 'Y', 1, 'Y', 5, 1),
  (14, '독서 모임 후기', '책 읽기 모임 진행했습니다', '2024-04-01 19:45:00', 'Y', 1, 'Y', 6, 2),
  (15, '자원봉사 후기', '지역 봉사 활동 참여했어요', '2024-05-01 09:15:00', 'Y', 1, 'Y', 7, 3),
  (16, '취미 활동 후기', '취미 활동 시간 가졌습니다', '2024-06-01 14:30:00', 'Y', 1, 'Y', 8, 1),
  (17, '여행 준비 과정', '여름 휴가 여행 준비 중', '2024-07-01 20:15:00', 'Y', 1, 'Y', 2, 2),
  (18, '건강 검진 후기', '정기 건강 검진 받았습니다', '2024-08-01 09:30:00', 'Y', 1, 'Y', 9, 3),
  (19, '동호회 모임 후기', '취미 동호회 모임 다녀왔어요', '2024-09-01 19:15:00', 'Y', 1, 'Y', 8, 1),
  (20, '교육 수강 후기', '새로운 기술 교육 수강했습니다', '2024-10-01 14:30:00', 'Y', 1, 'Y', 10, 2);
  
-- Participant 테이블에 데이터 삽입
INSERT INTO Participant (join_no, join_name, join_limit, join_period, join_title, join_contents, bucket_id, user_no)
VALUES
  (1, '홍길동', 10, '2023-04-01 10:00:00', '프로젝트 참여', '프로젝트 참여자 모집',1, 1),
  (2, '김철수', 8, '2023-05-01 15:00:00', '제주도 여행', '제주도 여행 참여자 모집',2, 2),
  (3, '이영희', 15, '2023-03-15 08:00:00', '운동 모임', '운동 모임 참여자 모집',3, 3),
  (4, '박민영', 12, '2023-06-01 14:00:00', '프로젝트 기획', '프로젝트 기획 팀 모집',1, 2),
  (5, '김수진', 9, '2023-07-15 18:00:00', '제주도 여행', '제주도 여행 추가 모집',2, 3),
  (6, '이철호', 18, '2023-08-01 09:30:00', '운동 클럽', '운동 클럽 회원 모집',3, 1),
  (7, '최영준', 14, '2023-09-30 13:00:00', '세미나 참여', '세미나 참여자 모집',1, 2),
  (8, '김지수', 11, '2023-10-15 19:30:00', '영화 관람', '영화 관람 모임 참여자 모집',2, 3),
  (9, '박소현', 16, '2023-11-01 18:00:00', '요리 모임', '요리 모임 회원 모집',3, 1),
  (10, '이민호', 13, '2023-12-20 18:30:00', '송년회', '송년회 참석자 모집',1, 2),
  (11, '김태우', 10, '2023-12-31 09:45:00', '새해 계획', '새해 계획 수립 모임',2, 3),
  (12, '박지영', 15, '2024-01-15 07:30:00', '등산 모임', '등산 모임 참여자 모집',3, 1),
  (13, '최민석', 12, '2024-02-01 14:45:00', '문화 행사', '문화 행사 참여자 모집',1, 2),
  (14, '김은지', 9, '2024-03-01 19:00:00', '독서 모임', '독서 모임 회원 모집',2, 3),
  (15, '이준호', 17, '2024-04-01 08:30:00', '봉사 활동', '봉사 활동 참여자 모집',3, 1),
  (16, '박민지', 11, '2024-05-01 13:30:00', '취미 활동', '취미 활동 모임 참여자 모집',1, 2),
  (17, '김성민', 14, '2024-06-15 19:30:00', '여행 준비', '여행 준비 모임 참여자 모집',2, 3),
  (18, '이지원', 10, '2024-07-15 08:45:00', '건강 검진', '건강 검진 참여자 모집',3, 1),
  (19, '최지혜', 13, '2024-08-01 18:30:00', '동호회 모임', '동호회 모임 참여자 모집',1, 2),
  (20, '김민수', 12, '2024-09-15 13:45:00', '교육 수강', '교육 수강 신청자 모집',2, 3);

-- JoinRequest 테이블에 데이터 삽입
 INSERT INTO JoinRequest (request_no, user_no, bucket_id, confirmedYN, request_date)
 VALUES
(1, 10, 4, 'Y', NOW()),
(2, 3, 2, 'Y', NOW()),
(3, 6, 4, 'Y', NOW()),
(4, 15, 1, 'N', NOW()),
(5, 14, 16, 'Y', NOW()),
(6, 13, 20, 'N', NOW()),
(7, 8, 10, 'N', NOW()),
(8, 16, 18, 'Y', NOW()),
(9, 17, 5, 'Y', NOW()),
(10, 4, 11, 'Y', NOW()),
(11, 6, 13, 'N', NOW()),
(12, 3, 17, 'N', NOW()),
(13, 2, 12, 'Y', NOW()),
(14, 8, 14, 'N', NOW()),
(15, 15, 16, 'N', NOW()),
(16, 4, 1, 'Y', NOW()),
(17, 7, 15, 'Y', NOW()),
(18, 5, 8, 'Y', NOW()),
(19, 20, 10, 'N', NOW()),
(20, 15, 18, 'Y', NOW());
 
-- Upload 테이블에 데이터 삽입
INSERT INTO Upload (file_number, file_content, file_location, board_no)
VALUES
  (1, '회의록.pdf', '/uploads/meeting/', 1),
  (2, '생일축하카드.jpg', '/uploads/birthday/', 2),
  (3, '운동일지.xlsx', '/uploads/exercise/', 3),
  (4, '프로젝트 기획서.docx', '/uploads/project/', 1),
  (5, '제주도 여행 사진.zip', '/uploads/travel/', 2),
  (6, '운동 루틴.pdf', '/uploads/fitness/', 3),
  (7, '세미나 자료.pptx', '/uploads/seminar/', 1),
  (8, '영화 후기.txt', '/uploads/movie/', 2),
  (9, '요리 레시피.docx', '/uploads/cooking/', 3),
  (10, '송년회 사진.jpg', '/uploads/event/', 1),
  (11, '새해 계획.xlsx', '/uploads/plan/', 2),
  (12, '등산 코스.pdf', '/uploads/hiking/', 3),
  (13, '문화 행사 포스터.jpg', '/uploads/culture/', 1),
  (14, '독서 모임 노트.docx', '/uploads/reading/', 2),
  (15, '봉사 활동 보고서.pdf', '/uploads/volunteer/', 3),
  (16, '취미 활동 사진.zip', '/uploads/hobby/', 1),
  (17, '여행 계획서.docx', '/uploads/travel/', 2),
  (18, '건강 검진 결과.pdf', '/uploads/health/', 3),
  (19, '동호회 모임 사진.jpg', '/uploads/club/', 1),
  (20, '교육 자료.pptx', '/uploads/education/', 2);

-- Comment 테이블에 데이터 삽입
INSERT INTO Comment (comment_id, board_no, comment_contents, reg_date, user_no)
VALUES
  (1, 1, '좋은 의견 감사합니다.', '2023-05-02 14:30:00', 2),
  (2, 2, '축하드립니다!', '2023-06-16 20:15:00', 3),
  (3, 3, '운동 열심히 하세요.', '2023-04-05 08:45:00', 1),
  (4, 1, '회의 잘 진행되길 바랍니다.', '2023-05-03 10:00:00', 3),
  (5, 2, '제주도 가고 싶네요.', '2023-06-17 14:00:00', 1),
  (6, 3, '운동 열심히 하시네요.', '2023-04-06 13:30:00', 2),
  (7, 1, '회의 안건 잘 정리해주셔서 감사합니다.', '2023-05-04 15:00:00', 2),
  (8, 2, '제주도 여행 잘 다녀오세요.', '2023-06-18 18:30:00', 3),
  (9, 3, '운동 효과가 있으셨나요?', '2023-04-07 09:00:00', 1),
  (10, 1, '회의 내용 잘 듣고 있습니다.', '2023-05-05 11:30:00', 3),
  (11, 2, '제주도 여행 즐겁게 다녀오세요.', '2023-06-19 13:00:00', 2),
  (12, 3, '운동 꾸준히 하세요.', '2023-04-08 16:45:00', 1),
  (13, 1, '회의 잘 진행되었네요.', '2023-05-06 14:00:00', 2),
  (14, 2, '제주도 여행 후기 기대됩니다.', '2023-06-20 19:30:00', 3),
  (15, 3, '운동 열심히 하시는 모습 보기 좋습니다.', '2023-04-09 10:15:00', 1),
  (16, 1, '회의 내용 잘 정리해주셔서 감사합니다.', '2023-05-07 16:00:00', 3),
  (17, 2, '제주도 여행 다녀오시길 바랍니다.', '2023-06-21 12:00:00', 2),
  (18, 3, '운동 꾸준히 하는 습관 좋습니다.', '2023-04-10 14:30:00', 1),
  (19, 1, '회의 내용 잘 공유해주셔서 감사합니다.', '2023-05-08 13:45:00', 2),
  (20, 2, '제주도 여행 즐겁게 다녀오세요.', '2023-06-22 17:00:00', 3);
  
  -- BookMark 테이블에 데이터 삽입
INSERT INTO BookMark (bookmark_no, bucket_id, user_no)
VALUES
  (1, 1, 2),
  (2, 2, 3),
  (3, 3, 1),
  (4, 1, 3),
  (5, 2, 1),
  (6, 3, 2),
  (7, 1, 1),
  (8, 2, 3),
  (9, 3, 2),
  (10, 1, 3),
  (11, 2, 1),
  (12, 3, 2),
  (13, 1, 2),
  (14, 2, 3),
  (15, 3, 1),
  (16, 1, 3),
  (17, 2, 2),
  (18, 3, 1),
  (19, 1, 2),
  (20, 2, 3);

-- MileStone 테이블에 데이터 삽입  
INSERT INTO MileStone (milestone_id, milestone_title, milestone_contents, milestone_date, milestone_end_date, milestone_progress, bucket_id) 
VALUES
(1, '여권 발급', '혼자 여행을 위한 여권을 발급받는다.', '2025-07-01 10:00:00', '2026-07-01 10:00:00', 100, 1),
(2, '항공권 예약', '목적지까지의 항공권을 예약한다.', '2025-07-10 14:00:00', '2026-07-01 10:00:00', 80, 1),
(3, '여행 경로 계획', '여행 동안 이동할 경로를 정한다.', '2025-07-15 09:30:00', '2026-07-01 10:00:00', 60, 1),
(4, '체력 훈련 시작', '마라톤을 위한 체력 훈련을 시작한다.', '2025-06-01 07:00:00', '2027-07-01 10:00:00', 40, 2),
(5, '10km 완주 연습', '10km 마라톤 완주 연습 실시.', '2025-06-15 06:30:00', '2030-07-01 10:00:00', 20, 2),
(6, '마라톤 참가 신청', '풀코스 마라톤 대회에 참가 신청한다.', '2025-07-05 12:00:00', '2029-07-01 10:00:00', 0, 2),
(7, '한식 조리사 학원 등록', '자격증을 위해 요리 학원 등록.', '2025-08-01 10:00:00', '2026-07-01 10:00:00', 100, 3),
(8, '기초 실습 수료', '기초 요리 실습 수료 완료.', '2025-08-10 11:00:00', '2029-07-01 10:00:00', 100, 3),
(9, '조리사 시험 접수', '조리사 자격증 시험에 접수한다.', '2025-08-20 13:00:00', '2028-07-01 10:00:00', 50, 3),
(10, '영어 회화반 등록', '해외 취업을 위한 영어 회화 수업 등록.', '2025-06-10 17:00:00', '2027-07-01 10:00:00', 100, 4),
(11, '이력서 영문 작성', '영문 이력서를 완성한다.', '2025-06-20 15:00:00', '2026-07-01 10:00:00', 70, 4),
(12, '취업 사이트 가입', '링크드인, 잡서치 등에 가입한다.', '2025-07-01 11:00:00', '2028-07-01 10:00:00', 50, 4),
(13, '자전거 구매', '산악 자전거를 구매한다.', '2025-05-01 10:00:00', '2027-07-01 10:00:00', 100, 5),
(14, '주말 훈련 4회 완수', '총 4회 자전거 훈련을 완료한다.', '2025-05-25 09:00:00', '2026-07-01 10:00:00', 75, 5),
(15, '강원도 라이딩 계획', '강원도로 라이딩 일정을 계획한다.', '2025-06-01 08:00:00', '2027-07-01 10:00:00', 30, 5),
(16, '독서 리스트 정리', '1년간 읽고 싶은 책 리스트 작성.', '2025-01-05 18:00:00', '2028-07-01 10:00:00', 100, 6),
(17, '월별 독서량 달성', '매월 2권 이상 책 읽기.', '2025-01-31 20:00:00', '2028-07-01 10:00:00', 80, 6),
(18, '독후감 작성', '읽은 책들에 대한 독후감 정리.', '2025-02-28 19:00:00', '2028-07-01 10:00:00', 60, 6),
(19, '사진 촬영 연습', '스튜디오에서 기본 촬영 기술 연습.', '2025-03-01 14:00:00', '2028-07-01 10:00:00', 100, 7),
(20, '포트폴리오 제작', '사진 포트폴리오를 제작한다.', '2025-04-10 16:00:00', '2029-07-01 10:00:00', 70, 7);

-- BucketListComment 테이블에 데이터 삽입 
INSERT INTO BucketListComment (bcomment_id, bucket_comment, bcomment_date, bucket_id, join_no, user_no) 
VALUES
(1, '저도 이 버킷 하고 있어요! 화이팅!', '2025-07-01 10:15:00', 1, 1, 2),
(2, '정말 멋진 도전이에요 👍', '2025-07-01 12:10:00', 2, 2, 3),
(3, '저도 함께 해보고 싶네요!', '2025-07-02 09:00:00', 3, 3, 4),
(4, '사진 보고 감동받았어요 ㅠㅠ', '2025-07-02 14:40:00', 1, 4, 5),
(5, '같이 하면 더 재밌을 것 같아요!', '2025-07-03 08:30:00',2 ,5 ,6),
(6, '응원합니다~!', '2025-07-03 10:50:00', 3, 6, 7),
(7, '버킷 너무 좋아요. 저도 도전!', '2025-07-04 11:15:00', 1, 7, 8),
(8, '힘들지만 해내보겠습니다!', '2025-07-04 13:30:00', 2, 8, 9),
(9, '혼자보다 같이가 좋아요!', '2025-07-05 15:00:00', 3, 9, 10),
(10, '오늘 시작했어요!', '2025-07-05 18:25:00', 1, 10, 11),
(11, '다음에 함께해요~', '2025-07-06 07:00:00', 3, 11, 12),
(12, '꾸준히 하는 게 쉽지 않네요 😅', '2025-07-06 09:45:00', 2, 12, 13),
(13, '다들 대단해요!!', '2025-07-06 11:30:00', 1, 13, 14),
(14, '버킷 인증 너무 멋져요!', '2025-07-07 10:10:00', 2, 14, 15),
(15, '응원 댓글 남기고 갑니다~', '2025-07-07 12:00:00', 3, 15, 16),
(16, '함께라서 더 의미 있네요', '2025-07-08 08:20:00', 2, 16, 17),
(17, '완료 인증 기대할게요!', '2025-07-08 13:45:00', 1, 17, 18),
(18, '어떻게 시작해야 할지 고민 중이에요', '2025-07-09 16:10:00', 2, 18, 19),
(19, '혼자지만 열심히 해보려구요!', '2025-07-09 18:35:00', 3, 19, 20),
(20, '오늘도 도전 성공!', '2025-07-10 07:50:00', 1, 20, 1);

-- Push 테이블에 데이터 삽입
INSERT INTO Push (rec_no, user_no, board_no)
VALUES
  (1, 1, 1),
  (2, 2, 2),
  (3, 3, 3),
  (4, 1, 4),
  (5, 2, 5),
  (6, 3, 6),
  (7, 1, 7),
  (8, 2, 8),
  (9, 3, 9),
  (10, 1, 10),
  (11, 2, 11),
  (12, 3, 12),
  (13, 1, 13),
  (14, 2, 14),
  (15, 3, 15),
  (16, 1, 16),
  (17, 2, 17),
  (18, 3, 18),
  (19, 1, 19),
  (20, 2, 20);
  
-- Report 테이블에 데이터 삽입
INSERT INTO Report (report_id, report_date, recon_no, user_no, board_no)
VALUES
  (1, '2023-05-01 13:00:00', 1, 2, 1),
  (2, '2023-06-01 11:30:00', 2, 3, 2),
  (3, '2023-04-15 15:45:00', 3, 1, 3),
  (4, '2023-07-01 10:00:00', 4, 2, 4),
  (5, '2023-08-01 14:30:00', 5, 3, 5),
  (6, '2023-09-01 09:15:00', 6, 1, 6),
  (7, '2023-10-01 16:00:00', 7, 2, 7),
  (8, '2023-11-01 12:45:00', 8, 3, 8),
  (9, '2023-12-01 18:30:00', 9, 1, 9),
  (10, '2023-12-31 15:00:00', 10, 2, 10),
  (11, '2024-01-01 11:00:00', 11, 3, 11),
  (12, '2024-02-01 08:45:00', 12, 1, 12),
  (13, '2024-03-01 14:15:00', 13, 2, 13),
  (14, '2024-04-01 19:00:00', 14, 3, 14),
  (15, '2024-05-01 10:30:00', 15, 1, 15),
  (16, '2024-06-01 15:45:00', 16, 2, 16),
  (17, '2024-07-01 13:00:00', 17, 3, 17),
  (18, '2024-08-01 09:30:00', 18, 1, 18),
  (19, '2024-09-01 16:00:00', 19, 2, 19),
  (20, '2024-10-01 14:15:00', 20, 3, 20);

 -- recommend 테이블 데이터 삽입
 INSERT INTO Recommend (rec_no, user_no, bucket_id)
 VALUES
(1, 6, 10),
(2, 20, 2),
(3, 7, 19),
(4, 9, 10),
(5, 5, 15),
(6, 16, 4),
(7, 4, 1),
(8, 1, 13),
(9, 17, 10),
(10, 14, 12),
(11, 1, 2),
(12, 15, 10),
(13, 4, 16),
(14, 20, 15),
(15, 8, 6),
(16, 5, 13),
(17, 3, 19),
(18, 16, 2),
(19, 14, 18),
(20, 5, 8);



















-- 참여제한인원수 조회
-- 참여신청 여부
-- 참여제한인원수 수정
-- 참여자 모집 삭제