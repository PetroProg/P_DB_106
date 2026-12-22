DROP DATABASE IF EXISTS db_aeroport;
CREATE DATABASE db_aeroport
DEFAULT CHARACTER SET utf8mb4
COLLATE utf8mb4_0900_as_ci;

SET GLOBAL local_infile = 1;
SET NAMES utf8mb4;
USE db_aeroport;

CREATE TABLE t_aeroport(
   aeroport_id INT AUTO_INCREMENT,
   code_iata VARCHAR(4) ,
   code_icao CHAR(4) ,
   nom VARCHAR(50) ,
   PRIMARY KEY(aeroport_id),
   UNIQUE(code_icao)
) ENGINE=InnoDB;

CREATE TABLE t_compagnie(
   compagnie_id INT AUTO_INCREMENT,
   code_iata CHAR(2) ,
   nom VARCHAR(50) ,
   aeroport_fk INT NOT NULL,
   PRIMARY KEY(compagnie_id),
   UNIQUE(code_iata),
   FOREIGN KEY(aeroport_fk) REFERENCES t_aeroport(aeroport_id)
) ENGINE=InnoDB;

CREATE TABLE t_type_avion(
   type_avion_id INT AUTO_INCREMENT,
   nom VARCHAR(50) ,
   description TEXT,
   PRIMARY KEY(type_avion_id)
) ENGINE=InnoDB;

CREATE TABLE t_avion(
   avion_id INT AUTO_INCREMENT,
   capacite SMALLINT CHECK(capacite >= 0),
   compagnie_fk INT NOT NULL,
   type_avion_fk INT NOT NULL,
   PRIMARY KEY(avion_id),
   FOREIGN KEY(compagnie_fk) REFERENCES t_compagnie(compagnie_id),
   FOREIGN KEY(type_avion_fk) REFERENCES t_type_avion(type_avion_id)
) ENGINE=InnoDB;

CREATE TABLE t_passager(
   passager_id INT AUTO_INCREMENT,
   numero_passeport CHAR(7) ,
   nom VARCHAR(50) ,
   prenom VARCHAR(50) ,
   PRIMARY KEY(passager_id),
   UNIQUE(numero_passeport)
) ENGINE=InnoDB;

CREATE TABLE t_programme_vol(
   numero_vol CHAR(6) ,
   heure_depart TIME,
   heure_arrivee TIME,
   lundi BOOLEAN DEFAULT 0,
   mardi BOOLEAN DEFAULT 0,
   mercredi BOOLEAN DEFAULT 0,
   jeudi BOOLEAN DEFAULT 0,
   vendredi BOOLEAN DEFAULT 0,
   samedi BOOLEAN DEFAULT 0,
   dimanche BOOLEAN DEFAULT 0,
   compagnie_fk INT NOT NULL,
   aeroport_arrivee_fk INT NOT NULL,
   aeroport_depart_fk INT NOT NULL,
   PRIMARY KEY(numero_vol),
   FOREIGN KEY(compagnie_fk) REFERENCES t_compagnie(compagnie_id),
   FOREIGN KEY(aeroport_arrivee_fk) REFERENCES t_aeroport(aeroport_id),
   FOREIGN KEY(aeroport_depart_fk) REFERENCES t_aeroport(aeroport_id)
) ENGINE=InnoDB;

CREATE TABLE t_vol(
   vol_id INT AUTO_INCREMENT,
   heure_depart TIME,
   heure_arrivee TIME,
   avion_fk INT NOT NULL,
   compagnie_fk INT NOT NULL,
   aeroport_arrivee_fk INT NOT NULL,
   aeroport_depart_fk INT NOT NULL,
   numero_vol_fk CHAR(6)  NOT NULL,
   PRIMARY KEY(vol_id),
   FOREIGN KEY(avion_fk) REFERENCES t_avion(avion_id),
   FOREIGN KEY(compagnie_fk) REFERENCES t_compagnie(compagnie_id),
   FOREIGN KEY(aeroport_arrivee_fk) REFERENCES t_aeroport(aeroport_id),
   FOREIGN KEY(aeroport_depart_fk) REFERENCES t_aeroport(aeroport_id),
   FOREIGN KEY(numero_vol_fk) REFERENCES t_programme_vol(numero_vol)
) ENGINE=InnoDB;

CREATE TABLE t_reservation(
   reservation_id INT AUTO_INCREMENT,
   siege VARCHAR(4),
   prix DECIMAL(10,2)  CHECK(prix >= 0),
   passager_fk INT NOT NULL,
   vol_fk INT NOT NULL,
   PRIMARY KEY(reservation_id),
   FOREIGN KEY(passager_fk) REFERENCES t_passager(passager_id),
   FOREIGN KEY(vol_fk) REFERENCES t_vol(vol_id)
) ENGINE=InnoDB;

LOAD DATA LOCAL INFILE '/scripts/exports_tsv_final/exports_tsv_final/t_type_avion.tsv'
INTO TABLE t_type_avion
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(type_avion_id, nom, description);

LOAD DATA LOCAL INFILE '/scripts/exports_tsv_final/exports_tsv_final/t_aeroport.tsv' 
INTO TABLE t_aeroport 
FIELDS TERMINATED BY '\t' 
LINES TERMINATED BY '\n' 
IGNORE 1 ROWS
(aeroport_id, @code, code_icao, nom)
SET code_iata = NULLIF(@code, 'NULL');

LOAD DATA LOCAL INFILE '/scripts/exports_tsv_final/exports_tsv_final/t_compagnie.tsv'
INTO TABLE t_compagnie
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(compagnie_id, code_iata, nom, aeroport_fk);

LOAD DATA LOCAL INFILE '/scripts/exports_tsv_final/exports_tsv_final/t_avion.tsv'
INTO TABLE t_avion
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(avion_id, capacite, compagnie_fk, type_avion_fk);

LOAD DATA LOCAL INFILE '/scripts/exports_tsv_final/exports_tsv_final/t_passager.tsv'
INTO TABLE t_passager
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(passager_id, numero_passeport, nom, prenom);

LOAD DATA LOCAL INFILE '/scripts/exports_tsv_final/exports_tsv_final/t_programme_vol.tsv'
INTO TABLE t_programme_vol
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(numero_vol, heure_depart, heure_arrivee, lundi, mardi, mercredi, jeudi, vendredi, samedi, dimanche, compagnie_fk, aeroport_arrivee_fk, aeroport_depart_fk);

LOAD DATA LOCAL INFILE '/scripts/exports_tsv_final/exports_tsv_final/t_vol.tsv'
INTO TABLE t_vol
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(vol_id, heure_depart, heure_arrivee, avion_fk, compagnie_fk, aeroport_arrivee_fk, aeroport_depart_fk, numero_vol_fk);

LOAD DATA LOCAL INFILE '/scripts/exports_tsv_final/exports_tsv_final/t_reservation.tsv'
INTO TABLE t_reservation
FIELDS TERMINATED BY '\t'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(reservation_id, siege, prix, passager_fk, vol_fk);