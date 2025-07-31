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
	 user_no 	INT	NOT NULL AUTO_INCREMENT ,
	 user_id 	INT	NOT NULL,
	 user_pw 	VARCHAR(255)	NOT NULL,
	 user_name 	VARCHAR(255)	NOT NULL,
	 user_gender 	CHAR(1)	NOT NULL,
	 user_phone 	VARCHAR(255)	NOT NULL,
	 user_img 	TEXT	NULL,
	 user_interest 	VARCHAR(255)	NULL,
	 user_withdrawal 	CHAR(1)	NOT NULL,
	 user_blacklistYN 	CHAR(1)	NOT NULL,
	 CONSTRAINT  PK_USER  PRIMARY KEY (user_no),
	 CONSTRAINT UC_USER_ID UNIQUE (user_id),
	 CONSTRAINT UC_USER_PHONE UNIQUE (user_phone)
) ENGINE=INNODB comment '회원';

CREATE TABLE IF NOT EXISTS Category  (
	 category_code INT	NOT NULL,
	 category_name VARCHAR(255)	NOT NULL,
	 CONSTRAINT  PK_CATEGORY  PRIMARY KEY (category_code)
) ENGINE=INNODB comment '카테고리';

CREATE TABLE if NOT EXISTS Friend  (
	 friend_no 	INT	NOT NULL AUTO_INCREMENT,
	 friend_id 	INT	NOT NULL,
	 friend_name 	VARCHAR(255)	NOT NULL,
	 friend_date 	DATETIME	NOT NULL,
	 user_no 	INT	NOT NULL,
	 CONSTRAINT  PK_FRIEND  PRIMARY KEY (friend_no),
	 CONSTRAINT  FK_FRIEND_USER  FOREIGN KEY (user_no) REFERENCES User(user_no)
) ENGINE=INNODB COMMENT '친구';



CREATE TABLE IF NOT EXISTS Post  (
	 board_no 	INT	NOT NULL,
	 board_title 	varchar(255)	NULL,
	 board_content 	varchar(255)	NULL,
	 board_date 	DATETIME	NULL,
	 board_replyYN 	CHAR(1)	NULL,
	 board_seq 	INT	NULL,
	 board_partYN 	CHAR(1)	NULL,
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
    bucket_views    INT NULL DEFAULT 0,
    bucket_participants    INT   NULL,
    bucket_milestoneRate    INT   NULL,
    bucket_rec    INT   NULL DEFAULT 0,
    user_no    INT   NOT NULL,
    CONSTRAINT  PK_BUCKETLIST  PRIMARY KEY (bucket_id),
    CONSTRAINT FK_BucketList_User FOREIGN KEY (user_no) REFERENCES user(user_no)
) ENGINE=INNODB comment '버킷리스트';


CREATE TABLE if NOT EXISTS Goalshared (
   friend_no 	INT  NOT NULL,
	bucket_id   INT  NOT NULL, 
   CONSTRAINT PK_GOALSHARED PRIMARY KEY (friend_no, bucket_id),
	CONSTRAINT FK_GOALSHARED_FRIEND FOREIGN KEY (friend_no) REFERENCES  Friend(friend_no),
	CONSTRAINT FK_GOALSHARED_BUCKET FOREIGN KEY (bucket_id) REFERENCES BucketList(bucket_id) ON DELETE CASCADE
) ENGINE=INNODB COMMENT '친구와공유한목표';


CREATE TABLE IF NOT EXISTS ReportContent  (
	 recon_no 	INT	NOT NULL,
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
   confirmedYN CHAR(1) DEFAULT 'Y',
   request_date DATETIME DEFAULT CURRENT_TIMESTAMP,
   CONSTRAINT  PK_JOINREQUEST        PRIMARY KEY (request_no),
   CONSTRAINT  FK_JOINREQUEST_USER   FOREIGN KEY (user_no)   REFERENCES USER(user_no),
   CONSTRAINT  FK_JOINREQUEST_BUCKET FOREIGN KEY (bucket_id) REFERENCES bucketlist(bucket_id) 
) ENGINE=INNODB COMMENT '참여신청';


CREATE TABLE IF NOT EXISTS Comment  (
	 comment_id 	INT	NOT NULL,
	 board_no 	INT	NOT NULL,
	 comment_contents 	TEXT	NOT NULL,
	 reg_date 	DATETIME	NOT NULL,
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
	 bookmark_no 	INT	NOT NULL,
	 bucket_id 	INT	NOT NULL,
	 user_no 	INT	NOT NULL,
	 CONSTRAINT  PK_BOOKMARK  PRIMARY KEY (bookmark_no),
	 CONSTRAINT FK_BookMark_BucketList FOREIGN KEY (bucket_id) REFERENCES BucketList(bucket_id),
	 CONSTRAINT FK_BookMark_User FOREIGN KEY (user_no) REFERENCES user(user_no)
) ENGINE=INNODB comment '북마크';

CREATE TABLE IF NOT EXISTS BucketListComment  (
    bcomment_id    INT   NOT NULL AUTO_INCREMENT,
    bucket_comment    TEXT   NOT NULL,
    bcomment_date    DATETIME  DEFAULT NOW(),
    bucket_id    INT   NOT NULL,
    join_no    INT   NOT NULL,
    user_no    INT   NOT NULL,
    CONSTRAINT  PK_BUCKETLISTCOMMENT  PRIMARY KEY (bcomment_id),
    CONSTRAINT FK_BucketListComment_BucketList FOREIGN KEY (bucket_id) REFERENCES bucketlist(bucket_id),
    CONSTRAINT FK_BucketListComment_Participant FOREIGN KEY (join_no) REFERENCES Participant(join_no),
    CONSTRAINT FK_BucketListComment_User FOREIGN KEY (user_no) REFERENCES user(user_no)
) ENGINE=INNODB COMMENT '버킷리스트댓글';

CREATE TABLE IF NOT EXISTS Report  (
	 report_id 	INT	NOT NULL,
	 report_date 	DATETIME	NULL,
	 recon_no 	INT	NOT NULL,
	 user_no 	INT	NOT NULL,
	 board_no 	INT	NOT NULL,
	 CONSTRAINT  PK_REPORT  PRIMARY KEY (report_id),
	 CONSTRAINT  FK_REPORT_ReportContent  FOREIGN KEY (recon_no) REFERENCES ReportContent(recon_no),
	 CONSTRAINT  FK_REPORT_USER  FOREIGN KEY (user_no) REFERENCES User(user_no),	 
	 CONSTRAINT  FK_REPORT_post  FOREIGN KEY (board_no) REFERENCES Post(board_no)	 	 
) ENGINE=INNODB COMMENT '게시글신고이력';

CREATE TABLE IF NOT EXISTS Push  (
	 rec_no 	INT	NOT NULL,
	 user_no 	INT	NOT NULL,
	 board_no 	INT	NOT NULL,
	 CONSTRAINT  PK_PUSH  PRIMARY KEY (rec_no),
	 CONSTRAINT  FK_PUSH_user  FOREIGN KEY (user_no) REFERENCES User(user_no),
	 CONSTRAINT  FK_PUSH_post  FOREIGN KEY (board_no) REFERENCES Post(board_no)
) ENGINE=INNODB COMMENT '회원별추천';


CREATE TABLE IF NOT EXISTS BucketListComment  (
	 bcomment_id 	INT	NOT NULL,
	 bucket_comment 	TEXT	NOT NULL,
	 bcomment_date 	DATETIME	NOT NULL,
	 bucket_id 	INT	NOT NULL,
	 join_no 	INT	NOT NULL,
	 user_no 	INT	NOT NULL,
	 CONSTRAINT  PK_BUCKETLISTCOMMENT  PRIMARY KEY (bcomment_id)
) ENGINE=INNODB COMMENT '버킷리스트댓글';

CREATE TABLE IF NOT EXISTS MileStone  (
    milestone_id    INT   NOT NULL AUTO_INCREMENT ,
    milestone_title    varchar(255)   NOT NULL,
    milestone_contents    TEXT   NOT NULL,
    milestone_date    DATETIME   NULL,
    milestone_end_date DATETIME NULL DEFAULT 0,
    milestone_progress    INT   NULL DEFAULT 0,
    bucket_id    INT   NOT NULL,
    CONSTRAINT  PK_MILESTONE  PRIMARY KEY (milestone_id),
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



  
