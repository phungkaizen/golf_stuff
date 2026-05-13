-- FILE: schema.sql
-- DESCRIPTION: MySQL/MariaDB schema for recreating the golf_stuff database structure.

CREATE DATABASE IF NOT EXISTS test_database;
USE test_database;

CREATE TABLE IF NOT EXISTS GOLFERS (
	golferID varchar(10) NOT NULL,
	firstName varchar(20) NOT NULL,
	middleInitial varchar(1) NOT NULL,
	lastName varchar(20) NOT NULL,
	handicap decimal(3,1) NOT NULL,
	PRIMARY KEY (golferID)
);

CREATE TABLE IF NOT EXISTS CLUB_TYPES (
	uniqueID tinyint NOT NULL AUTO_INCREMENT,
	clubName varchar(20) NOT NULL,
	PRIMARY KEY (uniqueID)
);

CREATE TABLE IF NOT EXISTS GOLF_COURSES (
	courseID varchar(10) NOT NULL,
	courseName varchar(50) NOT NULL,
	numTees tinyint NOT NULL,
	par tinyint NOT NULL DEFAULT 72,
	PRIMARY KEY (courseID)
);

CREATE TABLE IF NOT EXISTS TEE_INFORMATION (
	uniqueID smallint NOT NULL AUTO_INCREMENT,
	courseID varchar(10) NOT NULL,
	teeName varchar(10) NOT NULL,
	yardage int unsigned NOT NULL,
	rating decimal(4,1) NOT NULL,
	slope tinyint unsigned NOT NULL,
	PRIMARY KEY (uniqueID),
	CONSTRAINT fk_tee_information_course
		FOREIGN KEY (courseID) REFERENCES GOLF_COURSES (courseID)
);

CREATE TABLE IF NOT EXISTS ROUND_INFORMATION (
	roundID smallint NOT NULL AUTO_INCREMENT,
	golferID varchar(10) NOT NULL,
	teeID smallint NOT NULL,
	par tinyint NOT NULL,
	score tinyint NOT NULL,
	roundDate date NOT NULL,
	PRIMARY KEY (roundID),
	CONSTRAINT fk_round_information_golfer
		FOREIGN KEY (golferID) REFERENCES GOLFERS (golferID),
	CONSTRAINT fk_round_information_tee
		FOREIGN KEY (teeID) REFERENCES TEE_INFORMATION (uniqueID)
);

CREATE TABLE IF NOT EXISTS GOLF_CLUBS (
	uniqueID smallint NOT NULL AUTO_INCREMENT,
	golferID varchar(10) NOT NULL,
	clubID tinyint NOT NULL,
	lie decimal(3,1) DEFAULT -1.0,
	make varchar(20) DEFAULT 'N/A',
	model varchar(20) DEFAULT 'N/A',
	PRIMARY KEY (uniqueID),
	CONSTRAINT fk_golf_clubs_golfer
		FOREIGN KEY (golferID) REFERENCES GOLFERS (golferID),
	CONSTRAINT fk_golf_clubs_club_type
		FOREIGN KEY (clubID) REFERENCES CLUB_TYPES (uniqueID)
);

CREATE TABLE IF NOT EXISTS HOLE_INFORMATION (
	uniqueID int NOT NULL AUTO_INCREMENT,
	teeID smallint NOT NULL,
	holeNumber tinyint NOT NULL,
	yardage smallint unsigned NOT NULL,
	par tinyint NOT NULL,
	handicapRating tinyint NOT NULL,
	PRIMARY KEY (uniqueID),
	CONSTRAINT fk_hole_information_tee
		FOREIGN KEY (teeID) REFERENCES TEE_INFORMATION (uniqueID)
);
