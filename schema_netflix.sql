-- Create the database
CREATE DATABASE netflix_analysis_db;
USE netflix_analysis_db;

-- Create the titles table
CREATE TABLE netflix (
    show_id VARCHAR(20) PRIMARY KEY,
    type VARCHAR(10),
    title VARCHAR(255),
    director TEXT,
    cast TEXT,
    country VARCHAR(255),
    date_added VARCHAR(50),
    release_year YEAR,
    rating VARCHAR(20),
    duration VARCHAR(50),
    listed_in TEXT,
    description TEXT
);
USE netflix_analysis_db;
show tables;
select* from netflix;
select* from netflix_titles;
USE netflix_analysis_db;

LOAD DATA INFILE 'C:\ProgramData\MySQL\MySQL Server 8.0\Uploads\netflix_titles.csv'
INTO TABLE netflix
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
SHOW VARIABLES LIKE 'secure_file_priv';

USE netflix_analysis_db;

LOAD DATA LOCAL INFILE 'C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\netflix_titles.csv'
INTO TABLE netflix
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM netflix;







