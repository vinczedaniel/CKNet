CREATE DATABASE IF NOT EXISTS boxflow CHARACTER SET utf8mb4 COLLATE utf8mb4_hungarian_ci;
USE boxflow;

DROP TABLE IF EXISTS esemenyek;
DROP TABLE IF EXISTS uzenetek;
DROP TABLE IF EXISTS csomagok;

CREATE TABLE csomagok (
  kod        VARCHAR(16)  PRIMARY KEY,
  felado     VARCHAR(60)  NOT NULL,
  cel        VARCHAR(60)  NOT NULL,
  meret      ENUM('S','M','L','XL') NOT NULL,
  allapot    ENUM('felveve','valogatva','uton','kezbesitve','sikertelen') NOT NULL,
  varhato    DATE NULL
);

CREATE TABLE esemenyek (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  kod        VARCHAR(16) NOT NULL,
  idopont    DATETIME    NOT NULL,
  hely       VARCHAR(60) NOT NULL,
  leiras     VARCHAR(200) NOT NULL,
  FOREIGN KEY (kod) REFERENCES csomagok(kod)
);

CREATE TABLE uzenetek (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  nev        VARCHAR(80)  NOT NULL,
  email      VARCHAR(120) NOT NULL,
  csomagkod  VARCHAR(16)  NULL,
  uzenet     TEXT         NOT NULL,
  erkezett   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO csomagok VALUES
('BF-2026-000123','Budapest','Budapest','M','uton','2026-12-11'),
('BF-2026-000124','Győr','Budapest','S','kezbesitve','2026-12-10'),
('BF-2026-000125','Budapest','Győr','L','valogatva','2026-12-12'),
('BF-2026-000126','Budapest','Budapest','S','kezbesitve','2026-12-09'),
('BF-2026-000127','Győr','Győr','XL','felveve','2026-12-12');

INSERT INTO esemenyek (kod, idopont, hely, leiras) VALUES
('BF-2026-000123','2026-12-10 08:55','Budapest','A futár átvette a csomagot a feladótól.'),
('BF-2026-000123','2026-12-10 14:10','Budapest-Csepel','Beérkezett a csepeli raktárba.'),
('BF-2026-000123','2026-12-10 19:05','Budapest-Csepel','Válogatva, a holnapi kiszállításra beosztva.'),
('BF-2026-000123','2026-12-11 07:40','Budapest-Csepel','A futár elindult a csomaggal.'),
('BF-2026-000124','2026-12-09 10:20','Győr','A futár átvette a csomagot a feladótól.'),
('BF-2026-000124','2026-12-09 17:30','Győr','Beérkezett a győri raktárba, Budapestre indul.'),
('BF-2026-000124','2026-12-10 06:15','Budapest-Csepel','Beérkezett a csepeli raktárba.'),
('BF-2026-000124','2026-12-10 13:42','Budapest','Kézbesítve. Átvette: Tóth Péter.'),
('BF-2026-000125','2026-12-11 11:05','Budapest','A futár átvette a csomagot a feladótól.'),
('BF-2026-000125','2026-12-11 18:20','Budapest-Csepel','Válogatva, a győri járatra rakva.'),
('BF-2026-000126','2026-12-08 09:30','Budapest','A futár átvette a csomagot a feladótól.'),
('BF-2026-000126','2026-12-08 16:00','Budapest-Csepel','Beérkezett a csepeli raktárba.'),
('BF-2026-000126','2026-12-09 11:12','Budapest','Kézbesítve. Átvette: a portaszolgálat.'),
('BF-2026-000127','2026-12-11 15:45','Győr','A futár átvette a csomagot a feladótól.');

CREATE USER IF NOT EXISTS 'boxflow_web'@'localhost' IDENTIFIED BY 'BoxFlow!Web26';
GRANT SELECT ON boxflow.csomagok  TO 'boxflow_web'@'localhost';
GRANT SELECT ON boxflow.esemenyek TO 'boxflow_web'@'localhost';
GRANT INSERT ON boxflow.uzenetek  TO 'boxflow_web'@'localhost';
FLUSH PRIVILEGES;
