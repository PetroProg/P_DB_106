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
   nom VARCHAR(20) ,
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
   nom VARCHAR(20) ,
   prenom VARCHAR(20) ,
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
   prix DECIMAL(5,2)  CHECK(prix >= 0),
   passager_fk INT NOT NULL,
   vol_fk INT NOT NULL,
   PRIMARY KEY(reservation_id),
   FOREIGN KEY(passager_fk) REFERENCES t_passager(passager_id),
   FOREIGN KEY(vol_fk) REFERENCES t_vol(vol_id)
) ENGINE=InnoDB;