# RAPPORT - P_DB 106 SkyConnect
Autheur : Maltsev Petro

## Introduction

Dans le cadre de ce projet on doit créer la base des données d'un aéroport SkyConnect.
Ce projet consiste à apprendre créer, gérer et faire des manipulations avec la base des données complexes. 

## MCD et MLD - Version 1

La prémière vérsion était réalisée en binôme avec Quantin Dubard sur la feuille.
Ma partie réalisé était la logique des tables, leurs données et les liasons entre les tables

### MCD
![MCD](./img/MCD.png)
### MLD
![MLD](./img/MLD.png)

### La logique lors de la création des tables
**Table t_aeroport:**

1. icao_id est unique, donc il peut être representé comme un id (char 4). 
2. iata n'est pas unique mais utilisé pour l'affichage de l'aéroport dans le billet (char 3). 
3. nom_officiel est le nom officiel de l'aéroport (text). 

**Table t_passager:**

1. passager_passeport_id => le code unique du passeport qui varie entre 6 et 9 caractères. Peut être un id (varchar 9).
2. nom => le nom d'un passager (varchar 20).
3. prenom => le prénom d'un passager (varchar 20).

**Table t_type_avion:**

1. avion_type_id => le type d'un avion est unique qui peut être répresenter comme id (varchar 50).
2. modele => le modele d'un avion (varchar 50).
3. description => description d'un type d'avion (text).

**Table t_compagnie:**

1. compagnie_iata_id => le code unique de la compagnie qui est composé de 2 caractères (char 2).
2. nom_officiel d'une compagnie (text).
3. aeroport_icao_fk => la compagnie a toujours l'aéroport de référence (char 4).

**Table t_avion:**

1. avion_id => id d'un avion (int).
2. capacite => la capacité d'un avion n'est pas la même partout donc est une proprieté séparée (smallint).
3. compagnie_iata_fk => chaque avion appartient à une compagnie (char 2).
4. type_avion_fk => chaque avion a une type d'avion (varchar 50).

**Table t_vol_planifie:**

1. vol_planifie_id => id d'un vol planifié (int).
2. frequence => les jours stockés de chaque vol (varchar 70). Par exemple 'Mardi Vendredi Samedi'.
3. depart_horaire => l'heure planifié de départ (time).
4. compagnie_iata_fk => chaque vol est associé à une compagnie (char 2).
5. aeroport_depart_fk => aéroport de départ d'un avion (char 4).
6. aeroport_arrive_fk => aéroport d'arrivé d'un avion (char 4).

**Table t_vol_reel:**

1. vol_reel_id => id d'un vol réel (int).
2. jour => jour d'un vol (varchar 8).
3. heure_depart => heure de départ d'un avion (time).
4. heure_arrive => heure d'arrivé d'un avion (time).
5. date_vol => date du vol (date).
6. aeroport_depart_reel_fk => id d'un aéroport de départ (char 4).
7. compagnie_iata_fk => id d'une compagnie responsable pour ce vol (char 2).
8. avion_fk => id d'un avion responsable (int).
9. aeroport_arrive_reel_fk => id d'un aéroport d'arrivé (char 4).

**Table t_reservation:**

1. reservarion_id => id d'un réservation (int).
2. prix => le prix d'un siège (decimal 10,2)
3. siege => le ou les numéro sur les sièges (text).
4. passanger_passeport_fk => id d'un passeport du passager (varchar 9).
5. vol_planifie_fk => id d'un vol planifié (int).
6. vol_reel_fk => id d'un vol réel pour afficher les données changées (int).

## MCD et MLD - Version 2
### MCD
![MCD](./img/MCD_v2.png)
### MLD
![MLD](./img/MLD_v2.png)

### Les différences entre les versions

**Table t_type_avion:**

1. Le champ modele => nom en varchar 50
2. L'id avion_type_id => type_avion_id

**Table t_avion:**

1. Le champ compagnie_iata_fk => compagnie_fk
2. Les types de compagnie_fk et type_avion_fk ont changés

**Table t_compagnie:**

1. compagnie_iata_id => compagnie_id
2. Le champ code_iata ajouté
3. nom_officiel => nom
4. Le type du champ `nom` changé. text => varchar(50)
5. aeroport_icao_fk => aeroport_fk et son type changé

**Table t_aeroport:**

1. icao_id => aeroport_id
2. iata => code_iata
3. code_icao ajouté
4. nom_officiel => nom
5. Le type du champ `nom` changé. text => varchar(50)

**Table t_programme_vol:**

1. t_vol_planifie => t_programme_vol
2. vol_planifie_id => numero_vol
3. Le type du chamo `numero_vol` changé. int => char(6)
4. depart_horaire => heure_depart
5. Le champ `frequence` supprimé
6. Les champs avec les jours de la semaine sont ajoutés. Le type est boolean.
7. compagnie_iata_fk => compagnie_fk
8. Les types de foreigns keys changé.

**Table t_vol:**

1. t_vol_reel
2. `jour` supprimé
3. nouvelle liasion entre t_vol et t_programme_vol

**Table t_reservation:**

1. liasion supprimée entre `t_programme_vol` et `t_reservation` 
2. Le type du champ `siege` changé. text => varchar 4

**Table t_passager:**

1. passager_passeport_id => passager_id. Type changé de varchar 9 => int
2. Le champ `numero_passeport` ajouté avec le type char 7. 
3. Le nom et le prenom sont de type varchar 50 maintenant.

## Le script de création de la base des données

```sql
DROP DATABASE IF EXISTS db_aeroport; -- si la base des données existe on la supprime pour insérer la nouvelle

CREATE DATABASE db_aeroport
DEFAULT CHARACTER SET utf8mb4
COLLATE utf8mb4_0900_as_ci; 
-- la création de la base des données avec le charset utf8mb4. Il contient toutes les langues du monde. 
-- 0900 signifie la version la plus recente d'unicode qui est UCA 9.0.0
-- as => Accent Sensitive parce que on doit différéncier les données avec les accents et sans accents.
-- ci => Case Insensitive pour la recherche facile.

SET GLOBAL local_infile = 1; -- Permet de charger des fichiers CSV et TSV dans la base de données
SET NAMES utf8mb4; -- Attribue le charset utfmb4 à la console

capacite SMALLINT CHECK(capacite >= 0) --la table t_avion; avion ne peut pas avoir la capacité negative

prix DECIMAL(5,2)  CHECK(prix >= 0) --la table t_reservation; on ne peut pas avoir les prix negatif

lundi BOOLEAN DEFAULT 0 --pour chaque jour on mets le valeur par défaut pour que à chaque insértion on n'inserte pas les données à la main
```

A la fin de chaque table on définit ENGINE=InnoDB parce que pour les transactions on est obliger de l'utiliser.

## Le script d'insértion des données

```sql
LOAD DATA LOCAL INFILE '/scripts/src/exports_tsv_final/t_aeroport.tsv' -- le chemin absolu
INTO TABLE t_aeroport --la table
FIELDS TERMINATED BY '\t' --la fin de la colonne
LINES TERMINATED BY '\n' -- la fin des lignes
IGNORE 1 ROWS
(aeroport_id, @code, code_icao, nom) --les nom des colonnes
SET code_iata = NULLIF(@code, 'NULL'); --la variable qui remplace NULL de texte en valeur
```

## La marche à suivre pour lancer la base des données

1. Copiez le fichier `config/scripts/create_db.sql` dans `src/Docker/scripts`
2. Décompresser le dosssier `exports_tsv_final.zip`
3. Copiez le dossier `src/exports_tsv_final` dans `src/Docker/scripts`
4. Ensuite dans le dossier `src/Docker` renommer le fichier `.env.example` en `.env`.
5. Dans le dossier `src/Docker` lancez le git bash et effectuer la commande 
```Dockerfile 
docker compose up -d --build
```
6. Dans le gitbash lancez la commande:
```bash
docker exec -it db bash
```
7. Ensuite executez cette commande
```bash
mysql -u root -p --local-infile=1 < scripts/create_db.sql
```
8. Ouvrez  [`PHPMyAdmin`](http://localhost:8081/) pour vérifier si les données ont été bien insérées.

## Preuves de la création et des insértions
Les load data s'est terminés sans erreur.  
![preuve-insertion](./img/preuve-load_data.png)

![preuve-create_db](./img/preuve-create_db.png)

![phpmyadmin](./img/phpmyadmin.png)

![Type avion](./img/preuves-load_data/t_type_avion.png)

![Aeroport et compagnie](./img/preuves-load_data/t_aeroport_t_compagnie.png)

![Avion et passager](./img/preuves-load_data/t_avion_t_passager.png)

![Programme vol et vol](./img/preuves-load_data/t_programme_vol_t_vol.png)

![Réservation](./img/preuves-load_data/t_reservation.png)

## Les requêtes SQL

Requête 1.
```sql
SELECT *
FROM t_avion 
WHERE compagnie_fk = 60
ORDER BY capacite DESC
LIMIT 2;
```

Preuve :  
![preuve-1](./img/preuves-sql/preuve-1.png)

Requête 2.  
```sql
SELECT *
FROM t_vol
ORDER BY heure_depart DESC
LIMIT 3;
```

Preuve :  
![preuve-2](./img/preuves-sql/preuve-2.png)

Requête 3.  
```sql
SELECT COUNT(vol_id) AS nb_vols, compagnie_fk
FROM t_vol
GROUP BY compagnie_fk -- group by pour regrouper le nombre des vols par la compagnie
ORDER BY nb_vols DESC;
```

Preuve :  
![preuve-3](./img/preuves-sql/preuve-3.png)

Requête 4. 
```sql
SELECT p.nom, p.prenom, p.numero_passeport, a.nom
FROM t_reservation AS r
INNER JOIN t_passager AS p -- les 2 jointures pour obtenir les informations des 3 tables
ON r.passager_fk = p.passager_id
INNER JOIN t_vol AS v
ON r.vol_fk = v.vol_id
INNER JOIN t_aeroport AS a
ON v.aeroport_depart_fk = a.aeroport_id;
```

Preuve :  
![preuve-4](./img/preuves-sql/preuve-4.png)

Requête 5. 
Sans index cette requête prends une minute.
```sql
SELECT AVG(prix) AS prix_moyen, vol_fk 
FROM t_reservation
GROUP BY vol_fk -- le regroupement pour afficher le prix moyen par vol
ORDER BY prix_moyen ASC;
```

Preuve :  
![preuve-5](./img/preuves-sql/preuve-5.png)

Requête 6.  
```sql
SELECT a.nom AS aeroport, c.nom AS compagnie
FROM t_compagnie AS c 
RIGHT JOIN t_aeroport AS a -- la jointure qui va afficher les valeurs null de t_aeroport
ON c.aeroport_fk = a.aeroport_id;
```

Preuve :  
![preuve-6](./img/preuves-sql/preuve-6.png)

Requête 7.
```sql
SELECT c.nom, COUNT(a.avion_id) AS nb_avions 
FROM t_avion AS a 
RIGHT JOIN t_compagnie AS c  -- right join pour afficher tous les valeurs null de t_compagnie
ON a.compagnie_fk = c.compagnie_id
GROUP BY c.nom --regroupement à cause de COUNT
ORDER BY nb_avions DESC;
```

Preuve :  
![preuve-7](./img/preuves-sql/preuve-7.png)

Requête 8.
```sql
SELECT compagnie_fk, COUNT(vol_id) AS nb_vols
FROM t_vol
GROUP BY compagnie_fk --regroupement pour afficher le nombre des vols par compagnie
HAVING nb_vols >= 1500
ORDER BY nb_vols DESC
LIMIT 5;
```
Preuve :  
![preuve-8](./img/preuves-sql/preuve-8.png)

Requête 9.
```sql
SELECT c.nom AS nom_compagnie, a.nom AS nom_aeroport, COUNT(vol_id) AS nb_vols
FROM t_vol AS v 
INNER JOIN t_compagnie AS c -- les 2 jointures pour afficher les informations
ON v.compagnie_fk = c.compagnie_id
INNER JOIN t_aeroport AS a 
ON v.aeroport_depart_fk = a.aeroport_id
GROUP BY nom_compagnie, nom_aeroport --regroupement par 2 tables qui ne sont pas dans la fonction d'agrégation
ORDER BY nom_compagnie ASC, nb_vols DESC;
```

Preuve :   
![preuve-9](./img/preuves-sql/preuve-9.png)

Requête 10.
```sql
SELECT SUM(a.capacite) AS capacite_total, c.nom AS nom_compagnie, t.nom AS nom_type_avion
FROM t_avion AS a 
INNER JOIN t_type_avion AS t -- les 2 jointures pour recupérer les informations de tables
ON a.type_avion_fk = t.type_avion_id
INNER JOIN t_compagnie AS c 
ON a.compagnie_fk = c.compagnie_id
GROUP BY nom_compagnie, nom_type_avion -- group by par 2 tables qui ne sont pas pris en compte dans SUM
ORDER BY capacite_total DESC;
```

Preuve :   
![preuve-10](./img/preuves-sql/preuve-10.png)

Requête 11.
```sql
SELECT c.nom AS nom_compagnie
FROM t_compagnie AS c
WHERE c.compagnie_id NOT IN (
    SELECT DISTINCT compagnie_fk
    FROM t_avion
    WHERE compagnie_fk IS NOT NULL
) -- la requête imbriqué exigé selon le cahier des charges
ORDER BY nom_compagnie ASC;
```
Preuve :  
![preuve-11](./img/preuves-sql/preuve-11.png)

Requête 12.
```sql
SELECT p.numero_vol, p.heure_depart
FROM t_programme_vol AS p 
INNER JOIN t_aeroport AS a -- la jointure pour le tri par aeroport
ON p.aeroport_depart_fk = a.aeroport_id
WHERE a.code_iata = 'MPL'
AND a.nom LIKE '%Montpellier%';
```
Preuve :  
![preuve-12](./img/preuves-sql/preuve-12.png)

Requête 13.
```sql
SELECT COUNT(passager_id) AS total_passagers,
		SUM(numero_passeport REGEXP '^[A-Z][0-9]{6}$') AS total_valides,
        SUM(numero_passeport NOT REGEXP '^[A-Z][0-9]{6}$') AS total_invalides
FROM t_passager;
```
Preuve :  
![preuve-13](./img/preuves-sql/preuve-13.png)

Requête 14.

```sql
SELECT numero_vol
FROM t_programme_vol
WHERE numero_vol REGEXP '^(AM|SL)[0-9]8[0-9]{2}$' 
ORDER BY `t_programme_vol`.`numero_vol` DESC;
```

Preuve : 
![preuve-14](./img/preuves-sql/preuve-14.png)

Requête 15.
```sql
SELECT c.nom, COUNT(a.avion_id) AS nb_avions
FROM t_avion AS a
INNER JOIN t_type_avion AS t -- les 2 jointures pour le select
ON a.type_avion_fk = t.type_avion_id
INNER JOIN t_compagnie AS c 
ON a.compagnie_fk = c.compagnie_id
WHERE t.nom REGEXP '^(Airbus .?3[3458]0|Boeing ?7[478]7)'
GROUP BY c.nom --regroupement par nom de compagnie à cause de la fonction d'agrégation
HAVING nb_avions > 2
ORDER BY nb_avions DESC;
```
Preuve : 
![preuve-15](./img/preuves-sql/preuve-15.png)


La commande utilisé pour la structure de la table
```sql
DESCRIBE t_passager;
```

## Les indexes

1. Requête 1

Pour cette requête je trouve qu'on n'a pas forcement besoin des index parce que
- La table t_vol sera souvent en mode d'écriture. La création des index sur cette table peut empêcher la vitesse d'écriture.
- Il n'y a pas des fonctions d'agrégation lourdes qui exige beaucoup de temps.
- Ici, la sélection est faite en partie sur les ids et fks. MySQL crée automatiquement les index sur les champs avec les contraintes UNIQUE ou PRIMARY KEY.

A l'aide de cette commande on peut vérifier l'existance des index crée par le système
```sql
SHOW INDEX FROM t_vol;
```

![INDEX](./img/index-1.png)

2. Requête 2

Pour cette requête on a besoin d'un index à cause de la fonction d'agrégation.
Dans ce cas l'index doit être crée sur la colonne nom de la table t_aeroport pour accéler le regroupement.

```sql
CREATE INDEX idx_nom_aeroport ON t_aeroport(nom);
```

## Les utilisateurs

### Admin

```sql
CREATE ROLE 'admin_aeroport';

GRANT ALL PRIVILEGES ON db_aeroport.* TO 'admin_aeroport' WITH GRANT OPTION;

CREATE USER 'admin_aeroport'@'localhost' IDENTIFIED BY 'admin';

GRANT 'admin_aeroport' TO 'admin_aeroport'@'localhost';

SHOW GRANTS FOR 'admin_aeroport';
```

### Gestionnaire des vols

```sql
CREATE ROLE 'gestion_vol';

GRANT SELECT, INSERT, UPDATE, DELETE ON db_aeroport.t_programme_vol TO 'gestion_vol'@'localhost';

GRANT SELECT, INSERT, UPDATE, DELETE ON db_aeroport.t_vol TO 'gestion_vol'@'localhost';

GRANT SELECT ON db_aeroport.t_aeroport TO 'gestion_vol'@'localhost';

GRANT SELECT ON db_aeroport.t_compagnie TO 'gestion_vol'@'localhost';

GRANT SELECT ON db_aeroport.t_avion TO 'gestion_vol'@'localhost';

GRANT SELECT ON db_aeroport.t_type_avion TO 'gestion_vol'@'localhost';

CREATE USER 'gestion_vol'@'localhost' IDENTIFIED BY 'gestion_vol';

GRANT 'gestion_vol' TO 'gestion_vol'@'localhost';

SHOW GRANTS FOR 'gestion_vol';
```

### Agent des réservations

```sql
CREATE ROLE 'agent_reserv';

GRANT SELECT, INSERT, UPDATE ON db_aeroport.t_passager TO 'agent_reserv';

GRANT SELECT, INSERT, UPDATE ON db_aeroport.t_reservation TO 'agent_reserv';

GRANT SELECT ON db_aeroport.t_vol TO 'agent_reserv';

GRANT SELECT ON db_aeroport.t_programme_vol TO 'agent_reserv';

CREATE USER 'agent_reserv'@'localhost' IDENTIFIED BY 'agent_reserv';

GRANT 'agent_reserv' TO 'agent_reserv'@'localhost';

SHOW GRANTS FOR 'agent_reserv';
```

### Agent du comptoir

```sql
CREATE ROLE 'agent_compta';

GRANT SELECT, UPDATE ON db_aeroport.t_reservation TO 'agent_compta';

GRANT SELECT ON db_aeroport.t_passager TO 'agent_compta';

GRANT SELECT ON db_aeroport.t_vol TO 'agent_compta';

CREATE USER 'agent_compta'@'localhost' IDENTIFIED BY 'agent_compta';

GRANT 'agent_compta' TO 'agent_compta'@'localhost';

SHOW GRANTS FOR 'agent_compta';
```

### Analyste

```sql
CREATE ROLE 'analyste';

GRANT SELECT ON db_aeroport.* TO 'analyste';

CREATE USER 'analyste'@'localhost' IDENTIFIED BY 'analyste';

GRANT 'analyste' TO 'analyste'@'localhost';

SHOW GRANTS FOR 'analyste';
```

### Transactions

### Requête 1

```sql
START TRANSACTION;

DELETE FROM t_reservation WHERE vol_fk = 1;
DELETE FROM t_vol WHERE vol_id = 1;

ROLLBACK;

```

### Requête 2

```sql

```

## Sources

1. [REGEXP](https://www.geeksforgeeks.org/mysql/mysql-regular-expressions-regexp/)
2. [REGEXP](https://www.datacamp.com/doc/mysql/mysql-regexp)
3. [MySQL syntax](https://www.w3schools.com/sql/)
4. [Rapport de l'autre élève](https://github.com/b1t3zzZ/P_DB_106/blob/main/Rapport_100%25.md)
5. [Création de l'user](https://www.datacamp.com/doc/mysql/mysql-grant)