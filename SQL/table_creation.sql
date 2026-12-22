-- Netflix Content Analysis: table creation (MySQL 8.0+)
CREATE DATABASE IF NOT EXISTS netflix_db;
USE netflix_db;

DROP TABLE IF EXISTS title_genres;
DROP TABLE IF EXISTS title_countries;
DROP TABLE IF EXISTS titles;

CREATE TABLE titles (
    show_id          VARCHAR(10) PRIMARY KEY,
    type             VARCHAR(10),
    title            VARCHAR(255),
    director         TEXT,
    date_added       VARCHAR(10),
    release_year     INT,
    rating           VARCHAR(15),
    duration         VARCHAR(20),
    year_added       INT NULL,
    month_added      INT NULL,
    duration_minutes INT NULL,
    seasons          INT NULL,
    content_age      INT
);

CREATE TABLE title_countries (
    show_id VARCHAR(10),
    country VARCHAR(100),
    INDEX idx_countries_show (show_id)
);

CREATE TABLE title_genres (
    show_id VARCHAR(10),
    genre   VARCHAR(100),
    INDEX idx_genres_show (show_id)
);
