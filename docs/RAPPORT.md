# RAPPORT - P_DB 106 SkyConnect
Auteur : Maltsev Petro

## Introduction

Dans le cadre de ce projet on doit créer la base des données d'un aéroport SkyConnect.
Ce projet consiste à apprendre créer, gérer et faire des manipulations avec la base des données complexes. 

## MCD et MLD - Version 1

La première version a été réalisée en binôme avec Quentin Dubard sur feuille.
Ma partie réalisée était la logique des tables, leurs données et les liaisons entre les tables.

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
2. Le champ code_iata ajouté (contrainte `UNIQUE` dans SQL)
3. nom_officiel => nom
4. Le type du champ `nom` changé. text => varchar(50)
5. aeroport_icao_fk => aeroport_fk et son type changé

**Table t_aeroport:**

1. icao_id => aeroport_id
2. iata => code_iata (type changé de `CHAR(3)` à `VARCHAR(4)`)
3. code_icao ajouté (contrainte `UNIQUE` dans SQL)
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

1. t_vol_reel renommé en t_vol
2. `jour` supprimé
3. nouvelle liaison entre t_vol et t_programme_vol
4. `date_vol` supprimé car les fichiers TSV fournis par l'enseignant ne contiennent pas de champ date. **Limite introduite :** sans date, il est impossible de distinguer deux vols réels portant le même `numero_vol` effectués des jours différents, et la requête R2 (« vols les plus récents ») ne peut trier que sur `heure_depart` (et non sur une date complète).

**Table t_reservation:**

1. liasion supprimée entre `t_programme_vol` et `t_reservation` 
2. Le type du champ `siege` changé. text => varchar 4

**Table t_passager:**

1. passager_passeport_id => passager_id. Type changé de varchar 9 => int
2. Le champ `numero_passeport` ajouté avec le type `CHAR(7)` (contrainte `UNIQUE` dans SQL). 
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

prix DECIMAL(10,2)  CHECK(prix >= 0) --la table t_reservation; on ne peut pas avoir les prix negatif

lundi BOOLEAN DEFAULT 0 --pour chaque jour on mets le valeur par défaut pour que à chaque insértion on n'inserte pas les données à la main
```

A la fin de chaque table on définit ENGINE=InnoDB parce que pour les transactions on est obliger de l'utiliser.

## Le script d'insertion des données

Les 8 commandes `LOAD DATA LOCAL INFILE` complètes se trouvent dans [`config/scripts/create_db.sql`](../config/scripts/create_db.sql) (lignes 103 à 158). Exemple pour `t_aeroport` :

```sql
LOAD DATA LOCAL INFILE '/scripts/exports_tsv_final/exports_tsv_final/t_aeroport.tsv' -- chemin absolu dans le conteneur db (montage ./scripts:/scripts)
INTO TABLE t_aeroport -- la table cible
FIELDS TERMINATED BY '\t' -- séparateur de colonnes (tabulation)
LINES TERMINATED BY '\n' -- séparateur de lignes
IGNORE 1 ROWS
(aeroport_id, @code, code_icao, nom) -- ordre des colonnes du TSV
SET code_iata = NULLIF(@code, 'NULL'); -- convertit la chaîne 'NULL' en vraie valeur NULL
```

## Arborescence et montages Docker

```text
P_DB_106/
├── config/
│   └── scripts/
│       └── create_db.sql          # Création de la base, des 8 tables et des 8 LOAD DATA
├── docs/
│   ├── RAPPORT.md
│   └── img/
└── src/
    ├── exports_tsv_final.zip      # Archive contenant exports_tsv_final/*.tsv (8 fichiers)
    └── Docker/
        ├── .env.example           # À copier en .env
        ├── docker-compose.yml     # Services MySQL (db) et phpMyAdmin (phpmyadmin)
        └── scripts/               # Dossier monté dans le conteneur db (à préparer avant l'import)
            ├── create_db.sql
            └── exports_tsv_final/
                └── exports_tsv_final/
                    ├── t_aeroport.tsv
                    ├── t_avion.tsv
                    ├── t_compagnie.tsv
                    ├── t_passager.tsv
                    ├── t_programme_vol.tsv
                    ├── t_reservation.tsv
                    ├── t_type_avion.tsv
                    └── t_vol.tsv
```

Montages et ports définis dans [`src/Docker/docker-compose.yml`](../src/Docker/docker-compose.yml) :
- `./scripts:/scripts` : monte le dossier local `src/Docker/scripts/` vers `/scripts` dans le conteneur `db`. C'est pour cette raison que les chemins dans `create_db.sql` pointent vers `/scripts/exports_tsv_final/exports_tsv_final/...`.
- `dbdata:/var/lib/mysql` : volume nommé Docker pour conserver la base de données entre les redémarrages.
- Ports exposés : `6033:3306` pour MySQL (`db`) et `8081:80` pour phpMyAdmin (`pma`).

## La marche à suivre pour lancer la base des données

1. Copiez le fichier `config/scripts/create_db.sql` dans `src/Docker/scripts/create_db.sql`.
2. Décompressez l'archive `src/exports_tsv_final.zip` (sous Windows « Extraire tout » crée un dossier `exports_tsv_final/` contenant le sous-dossier `exports_tsv_final/` avec les 8 fichiers `.tsv`).
3. Copiez ce dossier `exports_tsv_final/` dans `src/Docker/scripts/` afin d'obtenir `src/Docker/scripts/exports_tsv_final/exports_tsv_final/*.tsv` (comme dans l'arborescence ci-dessus). *(Avec `unzip` ou 7-Zip en « Extraire ici », placez manuellement les `.tsv` dans ce même chemin.)*
4. Dans `src/Docker/`, copiez `.env.example` en `.env` (ne pas supprimer `.env.example`).
5. Dans `src/Docker/`, ouvrez un terminal (Git Bash / PowerShell) et lancez :
```bash
docker compose up -d --build
```
6. Entrez dans le conteneur MySQL :
```bash
docker exec -it db bash
```
7. Exécutez le script d'initialisation et d'import (mot de passe `root`) :
```bash
mysql -u root -p --local-infile=1 < /scripts/create_db.sql
```
8. Ouvrez [`phpMyAdmin`](http://localhost:8081/) pour vérifier que les 8 tables et leurs données ont bien été importées. *(Les fichiers copiés dans `src/Docker/scripts/` sont ignorés par `.gitignore` afin d'éviter de dupliquer les `.tsv` et le script dans Git.)*
9. Identifiants de connexion dans phpMyAdmin : `serveur` : `db`, `utilisateur` : `root`, `mot de passe` : `root`.

## Preuves de la création et des insertions
Les commandes `LOAD DATA` se sont terminées sans erreur (`0 Deleted`, `0 Skipped`, `0 Warnings` sur les 8 tables).
*(Remarque : les 5 captures ci-dessous ont été réalisées lors de l'import initial, avant le changement de chemins et la mise en archive `src/exports_tsv_final.zip`. Elles affichent donc l'ancien chemin `/scripts/src/exports_tsv_final/...`, tandis que le script actuel `config/scripts/create_db.sql` utilise `/scripts/exports_tsv_final/exports_tsv_final/...` pour correspondre à la structure créée lors de la décompression du `.zip` sous Windows. Les 8 fichiers `.tsv` et les nombres de lignes importées restent identiques.)*  
![preuve-insertion](./img/preuve-load_data.png)

![preuve-create_db](./img/preuve-create_db.png)

![phpmyadmin](./img/phpmyadmin.png)  
*(Remarque : dans l'aperçu phpMyAdmin ci-dessus, `5077459 total` est une estimation InnoDB ; le nombre exact de réservations importées est `5455883`, confirmé par la preuve `t_reservation.png` ci-dessous et par `SELECT COUNT(*) FROM t_reservation;`.)*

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
INNER JOIN t_passager AS p -- les 3 jointures permettent de relier 4 tables (réservation, passager, vol, aéroport)
ON r.passager_fk = p.passager_id
INNER JOIN t_vol AS v
ON r.vol_fk = v.vol_id
INNER JOIN t_aeroport AS a
ON v.aeroport_depart_fk = a.aeroport_id;
```

Preuve :  
![preuve-4](./img/preuves-sql/preuve-4.png)

Requête 5. 
Cette requête prend environ une minute car elle agrège les 5,45 millions de lignes de `t_reservation` et doit lire la colonne `prix` (bien que `vol_fk` soit déjà indexé comme clé étrangère).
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
RIGHT JOIN t_aeroport AS a -- garde tous les aéroports ; s'il n'y a aucune compagnie liée, la colonne compagnie affiche NULL
ON c.aeroport_fk = a.aeroport_id;
```

Preuve :  
![preuve-6](./img/preuves-sql/preuve-6.png)

Requête 7.
```sql
SELECT c.nom, COUNT(a.avion_id) AS nb_avions 
FROM t_avion AS a 
RIGHT JOIN t_compagnie AS c -- garde toutes les compagnies ; sans avion correspondant, les colonnes de t_avion valent NULL
ON a.compagnie_fk = c.compagnie_id
GROUP BY c.nom -- regroupement par compagnie à cause de COUNT
ORDER BY nb_avions DESC;
```
On utilise `COUNT(a.avion_id)` et pas `COUNT(*)` car `COUNT(colonne)` ignore les valeurs `NULL` : les compagnies sans avion affichent donc `0` au lieu de `1`.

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
GROUP BY nom_compagnie, nom_aeroport -- regroupement sur les 2 colonnes hors fonction d'agrégation
ORDER BY nom_compagnie ASC, nb_vols DESC;
```

Preuve :   
![preuve-9](./img/preuves-sql/preuve-9.png)

Requête 10.
```sql
SELECT SUM(a.capacite) AS capacite_total, c.nom AS nom_compagnie, t.nom AS nom_type_avion
FROM t_avion AS a 
INNER JOIN t_type_avion AS t -- les 2 jointures pour récupérer les informations des tables
ON a.type_avion_fk = t.type_avion_id
INNER JOIN t_compagnie AS c 
ON a.compagnie_fk = c.compagnie_id
GROUP BY nom_compagnie, nom_type_avion -- regroupement sur les 2 colonnes hors SUM
ORDER BY capacite_total DESC;
```
*(L'alias `capacite_total` est conservé tel quel dans la requête afin de rester cohérent avec la capture `preuve-10.png` ; en français correct il correspond à « capacité totale ».)*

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
INNER JOIN t_aeroport AS a -- jointure pour relier le programme de vol à son aéroport de départ et filtrer sans connaître aeroport_id
ON p.aeroport_depart_fk = a.aeroport_id
WHERE a.code_iata = 'MPL'
AND a.nom LIKE '%Montpellier%'; -- condition ajoutée car le code IATA peut ne pas être unique
```
Preuve :   
![preuve-12](./img/preuves-sql/preuve-12.png)

Requête 13.

La commande utilisée au préalable pour vérifier la structure de la table `t_passager` (types `CHAR(7)`, `VARCHAR(50)` et contrainte `UNIQUE` sur `numero_passeport`) :
```sql
DESCRIBE t_passager;
```

```sql
SELECT COUNT(passager_id) AS total_passagers,
		SUM(numero_passeport REGEXP '^[A-Z][0-9]{6}$') AS total_valides,
        SUM(numero_passeport NOT REGEXP '^[A-Z][0-9]{6}$') AS total_invalides
FROM t_passager;
```
Explication du `REGEXP '^[A-Z][0-9]{6}$'` :
- `^` et `$` : obligent toute la chaîne à respecter le format du début à la fin.
- `[A-Z]` : une lettre au début du numéro de passeport.
- `[0-9]{6}` : exactement 6 chiffres ensuite.
- `SUM(...)` : en MySQL, une condition vraie vaut `1` et fausse vaut `0`, ce qui permet de compter directement les passeports valides (`REGEXP`) et invalides (`NOT REGEXP`).

Preuve :    
![preuve-13](./img/preuves-sql/preuve-13.png)

Requête 14.

```sql
SELECT numero_vol
FROM t_programme_vol
WHERE numero_vol REGEXP '^(AM|SL)[0-9]8[0-9]{2}$' 
ORDER BY `t_programme_vol`.`numero_vol` DESC;
```
Explication du `REGEXP '^(AM|SL)[0-9]8[0-9]{2}$'` :
- `^(AM|SL)` : le numéro de vol commence par `AM` ou `SL`.
- `[0-9]` : un premier chiffre quelconque.
- `8` : le 2ème chiffre doit obligatoirement être `8`.
- `[0-9]{2}$` : exactement deux derniers chiffres jusqu'à la fin de la chaîne (4 chiffres au total).

Preuve :  
![preuve-14](./img/preuves-sql/preuve-14.png)

Requête 15.
```sql
SELECT c.nom, COUNT(a.avion_id) AS nb_avions
FROM t_avion AS a
INNER JOIN t_type_avion AS t -- jointure pour récupérer le nom du modèle d'avion
ON a.type_avion_fk = t.type_avion_id
INNER JOIN t_compagnie AS c -- jointure pour récupérer le nom de la compagnie
ON a.compagnie_fk = c.compagnie_id
WHERE t.nom REGEXP '^(Airbus .?3[3458]0|Boeing ?7[478]7)'
GROUP BY c.nom -- regroupement par nom de compagnie à cause de la fonction d'agrégation
HAVING nb_avions > 2 -- filtre après le GROUP BY pour garder uniquement les compagnies avec plus de 2 avions
ORDER BY nb_avions DESC;
```
Explication du `REGEXP '^(Airbus .?3[3458]0|Boeing ?7[478]7)'` :
- `^` : vérifie le début du nom de modèle (dans nos données, tous les noms concernés commencent par `Airbus` ou `Boeing`).
- `Airbus .?3[3458]0` : cherche `Airbus`, un espace, un caractère optionnel (`.?`, par exemple le `A` dans `Airbus A380`), puis les séries `330`, `340`, `350` ou `380`.
- `|` : correspond à un OU logique entre les deux constructeurs.
- `Boeing ?7[478]7` : cherche `Boeing`, un espace optionnel (` ?`), puis les séries `747`, `777` ou `787`.

Preuve :   
![preuve-15](./img/preuves-sql/preuve-15.png)

## Les index

Avant de créer de nouveaux index, on vérifie ceux qui existent déjà sur `t_vol` avec `SHOW INDEX`. Avec le moteur InnoDB, MySQL crée automatiquement des index sur les clés primaires (`PRIMARY KEY`), les contraintes `UNIQUE` et les clés étrangères (`FOREIGN KEY`) :

```sql
SHOW INDEX FROM t_vol;
```

![INDEX](./img/preuves-index/index-1.png)

On voit que `vol_id` et toutes les clés étrangères (`compagnie_fk`, `aeroport_depart_fk`, etc.) sont déjà indexés, mais pas la colonne `heure_depart`.

### 1. Requête 1

```sql
SELECT V.vol_id, V.heure_depart, V.heure_arrivee, C.nom AS compagnie
FROM t_vol AS V
INNER JOIN t_compagnie AS C ON V.compagnie_fk = C.compagnie_id
WHERE V.compagnie_fk = 3 AND V.heure_depart > '12:00:00'
ORDER BY V.heure_depart DESC;
```

**Index déjà existants (pas besoin de les créer) :**
- `t_compagnie.compagnie_id` (`PRIMARY KEY`) : permet de trouver la compagnie directement (`type = const`).
- `t_vol.compagnie_fk` (index de clé étrangère).

**Plan d'exécution avant (`EXPLAIN` / `EXPLAIN ANALYZE`) :**

![explain-1](./img/preuves-index/explain-1.png)

MySQL lit les 2 771 vols de la compagnie `3`, filtre ensuite `heure_depart > '12:00:00'` (835 lignes gardées) et doit faire un tri supplémentaire (`Using filesort`) pour `ORDER BY V.heure_depart DESC`. Coût estimé : `2863.36`, temps réel : `~43.3 ms`.

**Index à créer :**
On crée un index composite sur `(compagnie_fk, heure_depart)` : on met d'abord la colonne testée par égalité (`compagnie_fk = 3`), puis la colonne utilisée pour la plage (`> '12:00:00'`) et le tri (`ORDER BY`).

```sql
CREATE INDEX idx_vol_compagnie_depart ON t_vol(compagnie_fk, heure_depart);
```
![index-create](./img/preuves-index/create_idx-1.png)

**Plan d'exécution après (`EXPLAIN` / `EXPLAIN ANALYZE`) :**

![idx-2](./img/preuves-index/explain-2.png)

Résultat :
- MySQL passe de 2 771 lignes lues à exactement 835 (`filtered = 100%`).
- `Using filesort` disparaît complètement car MySQL lit l'index dans l'ordre inverse (`Backward index scan`) pour `ORDER BY V.heure_depart DESC`.
- Le coût passe de `2863.36` à `376.01` et le temps réel passe de `~43.3 ms` à `~1.1 ms`.

### 2. Requête 2

```sql
SELECT A.nom AS aeroport, COUNT(V.vol_id) AS nombre_vols
FROM t_vol AS V
INNER JOIN t_aeroport AS A ON V.aeroport_depart_fk = A.aeroport_id
WHERE V.heure_depart > '10:00:00'
GROUP BY A.nom
ORDER BY nombre_vols DESC;
```

**Index déjà existants (pas besoin de les créer) :**
- `t_aeroport.aeroport_id` (`PRIMARY KEY`) : utilisé pour la jointure (`type = eq_ref`, 1 ligne par vol).
- `t_vol.aeroport_depart_fk` (index de clé étrangère).

**Plan d'exécution avant (`EXPLAIN` / `EXPLAIN ANALYZE`) :**

![explain-3](./img/preuves-index/explain-3.png)

Sans index adapté sur `t_vol`, MySQL fait un scan complet de toute la table (`type = ALL`, 321 079 lignes). Coût estimé : `150871.93`, temps réel : `~378.5 ms`.

**Tests d'index écartés :**
- Un index sur `t_aeroport(nom)` n'est pas utilisé par MySQL (il choisit `PRIMARY` sur `t_aeroport` et garde `type = ALL` sur `t_vol`).
- Un index simple sur `t_vol(heure_depart)` est aussi ignoré (`type = ALL`), car `heure_depart > '10:00:00'` concerne plus de la moitié de la table (~180 933 lignes sur 321 911).

**Index à créer :**
On crée un index composite couvrant sur `t_vol(heure_depart, aeroport_depart_fk)` :

```sql
CREATE INDEX idx_vol_depart_aeroport ON t_vol(heure_depart, aeroport_depart_fk);
```
![create-idx](./img/preuves-index/idx-2.png)

Cet index contient `heure_depart` (pour le `WHERE`), `aeroport_depart_fk` (pour le `JOIN`), et en InnoDB la clé primaire `vol_id` (pour `COUNT(V.vol_id)`) est automatiquement incluse dans l'index. MySQL peut donc lire uniquement l'index (`Using index`) sans parcourir toute la table `t_vol`.

**Plan d'exécution après (`EXPLAIN` / `EXPLAIN ANALYZE`) :**

![explain-4](./img/preuves-index/explain-4.png)

Résultat :
- On passe d'un scan complet (`ALL`) à un parcours d'index couvrant (`range` + `Using index`).
- `Using temporary; Using filesort` restent normaux ici car on regroupe par `A.nom` et on trie par une valeur calculée (`COUNT(V.vol_id) DESC`).
- Le coût passe de `150871.93` à `88532.51` et le temps réel passe de `~378.5 ms` à `~150.2 ms` (plus de 2,5x plus rapide).

## Les utilisateurs et rôles

Pour bien séparer les **rôles** (ensemble de droits) des **comptes utilisateurs**, j'utilise le préfixe `r_` pour les rôles et `u_` pour les utilisateurs.  
On respecte toujours le même ordre de commandes :
1. Créer le rôle (`CREATE ROLE`).
2. Donner les privilèges au **rôle** (`GRANT ... TO 'r_...'`).
3. Créer le compte utilisateur (`CREATE USER`).
4. Attribuer le rôle à l'utilisateur (`GRANT 'r_...' TO 'u_...'@'localhost'`).
5. Activer le rôle par défaut à la connexion (`SET DEFAULT ROLE`), car en MySQL 8 un rôle attribué reste inactif tant qu'il n'est pas activé.

### Administrateur

L'administrateur a tous les droits sur `db_aeroport.*` ainsi que `CREATE USER` et `ROLE_ADMIN` sur `*.*` (`WITH GRANT OPTION`), car en MySQL la gestion des comptes et des rôles est un privilège global (non inclus dans `db_aeroport.*`).

```sql
CREATE ROLE 'r_admin_aeroport';

GRANT ALL PRIVILEGES ON db_aeroport.* TO 'r_admin_aeroport' WITH GRANT OPTION;
GRANT CREATE USER, ROLE_ADMIN ON *.* TO 'r_admin_aeroport' WITH GRANT OPTION;

CREATE USER 'u_admin'@'localhost' IDENTIFIED BY 'AdminPass123!';
GRANT 'r_admin_aeroport' TO 'u_admin'@'localhost';
SET DEFAULT ROLE 'r_admin_aeroport' TO 'u_admin'@'localhost';

SHOW GRANTS FOR 'u_admin'@'localhost' USING 'r_admin_aeroport';
```

![admin](./img/preuves-user/admin.png)

### Gestionnaire des vols

Il gère la planification et les vols réels (`t_programme_vol` et `t_vol`) et peut consulter les tables liées (aéroports, compagnies, avions, types d'avions).

```sql
CREATE ROLE 'r_gestionnaire_vol';

GRANT SELECT, INSERT, UPDATE, DELETE ON db_aeroport.t_programme_vol TO 'r_gestionnaire_vol';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_aeroport.t_vol TO 'r_gestionnaire_vol';
GRANT SELECT ON db_aeroport.t_aeroport TO 'r_gestionnaire_vol';
GRANT SELECT ON db_aeroport.t_compagnie TO 'r_gestionnaire_vol';
GRANT SELECT ON db_aeroport.t_avion TO 'r_gestionnaire_vol';
GRANT SELECT ON db_aeroport.t_type_avion TO 'r_gestionnaire_vol';

CREATE USER 'u_gestionnaire'@'localhost' IDENTIFIED BY 'GestPass123!';
GRANT 'r_gestionnaire_vol' TO 'u_gestionnaire'@'localhost';
SET DEFAULT ROLE 'r_gestionnaire_vol' TO 'u_gestionnaire'@'localhost';

SHOW GRANTS FOR 'u_gestionnaire'@'localhost' USING 'r_gestionnaire_vol';
```

![gest-vol](./img/preuves-user/gest-vol.png)

### Agent de réservation

Il peut ajouter et modifier les passagers et les réservations, et consulter les vols et programmes de vol (sans droit de suppression).

```sql
CREATE ROLE 'r_agent_reservation';

GRANT SELECT, INSERT, UPDATE ON db_aeroport.t_passager TO 'r_agent_reservation';
GRANT SELECT, INSERT, UPDATE ON db_aeroport.t_reservation TO 'r_agent_reservation';
GRANT SELECT ON db_aeroport.t_vol TO 'r_agent_reservation';
GRANT SELECT ON db_aeroport.t_programme_vol TO 'r_agent_reservation';
GRANT SELECT ON db_aeroport.t_aeroport TO 'r_agent_reservation';
GRANT SELECT ON db_aeroport.t_compagnie TO 'r_agent_reservation';

CREATE USER 'u_reservation'@'localhost' IDENTIFIED BY 'ResPass123!';
GRANT 'r_agent_reservation' TO 'u_reservation'@'localhost';
SET DEFAULT ROLE 'r_agent_reservation' TO 'u_reservation'@'localhost';

SHOW GRANTS FOR 'u_reservation'@'localhost' USING 'r_agent_reservation';
```

![ag_reserv](./img/preuves-user/ag_reserv.png)

### Agent de comptoir

Il peut vérifier les réservations, les passagers et les vols, mais ne peut modifier **que la colonne `siege`** dans `t_reservation` (il ne peut ni changer le prix, ni créer ou supprimer une réservation).

```sql
CREATE ROLE 'r_agent_comptoir';

GRANT SELECT, UPDATE (siege) ON db_aeroport.t_reservation TO 'r_agent_comptoir';
GRANT SELECT ON db_aeroport.t_passager TO 'r_agent_comptoir';
GRANT SELECT ON db_aeroport.t_vol TO 'r_agent_comptoir';

CREATE USER 'u_comptoir'@'localhost' IDENTIFIED BY 'CompPass123!';
GRANT 'r_agent_comptoir' TO 'u_comptoir'@'localhost';
SET DEFAULT ROLE 'r_agent_comptoir' TO 'u_comptoir'@'localhost';

SHOW GRANTS FOR 'u_comptoir'@'localhost' USING 'r_agent_comptoir';
```

![ag-compt](./img/preuves-user/ag-compt.png)

### Analyste

Il a uniquement un accès en lecture (`SELECT`) sur toute la base `db_aeroport`.

```sql
CREATE ROLE 'r_analyste';

GRANT SELECT ON db_aeroport.* TO 'r_analyste';

CREATE USER 'u_analyste'@'localhost' IDENTIFIED BY 'AnaPass123!';
GRANT 'r_analyste' TO 'u_analyste'@'localhost';
SET DEFAULT ROLE 'r_analyste' TO 'u_analyste'@'localhost';

SHOW GRANTS FOR 'u_analyste'@'localhost' USING 'r_analyste';
```

![analyste](./img/preuves-user/analyste.png)

### Vérification de l'activation et des droits

Après connexion avec chaque utilisateur, `SELECT CURRENT_ROLE();` confirme que le rôle par défaut est bien actif (`r_admin_aeroport`, `r_gestionnaire_vol`, `r_agent_reservation`, `r_agent_comptoir`, `r_analyste`).  
Tests effectués en base :
- `u_admin` : création d'un rôle et d'un compte temporaire, attribution de droits sur `db_aeroport`, puis suppression → **réussi**.
- `u_comptoir` :
  - `UPDATE db_aeroport.t_reservation SET siege = siege WHERE reservation_id = 14327;` → **autorisé**.
  - `UPDATE db_aeroport.t_reservation SET prix = 999.99 WHERE reservation_id = 14327;` → **refusé** (`ERROR 1143 : UPDATE command denied ... for column 'prix'`).
  - `DELETE FROM db_aeroport.t_reservation WHERE reservation_id = 14327;` → **refusé** (`ERROR 1142 : DELETE command denied`).
- `u_analyste` :
  - `SELECT COUNT(*) FROM db_aeroport.t_aeroport;` → **autorisé** (`9854`).
  - `DELETE FROM db_aeroport.t_aeroport WHERE aeroport_id = 1;` → **refusé** (`ERROR 1142 : DELETE command denied`).

## Transactions

### Cas 1 : Annulation d'un vol

```sql
START TRANSACTION;

DELETE FROM t_reservation WHERE vol_fk = 12171;
DELETE FROM t_vol WHERE vol_id = 12171;

COMMIT;
```

Explication :
- **Pourquoi une transaction :** les deux `DELETE` forment une seule opération atomique. Si une erreur survient entre les deux commandes, tout est annulé afin de ne jamais laisser de réservations orphelines.
- **Ordre des requêtes :** on supprime d'abord les réservations liées (`t_reservation`) avant de supprimer le vol (`t_vol`), à cause de la contrainte de clé étrangère `vol_fk` vers `t_vol(vol_id)`.
- **Validation vs test (`COMMIT` / `ROLLBACK`) :**
  - `COMMIT;` finalise réellement l'annulation du vol en enregistrant définitivement les suppressions dans la base.
  - `ROLLBACK;` annule toutes les modifications effectuées depuis `START TRANSACTION;`. On l'utilise en cas d'erreur, ou pour **tester** la transaction sans détruire les données de la base.

Test effectué avec `ROLLBACK;` sur le vol `12171` :
- Avant la transaction : `96` réservations et `1` vol.
- Après les deux `DELETE` (dans la transaction) : `0` réservation et `0` vol.
- Après `ROLLBACK;` : les `96` réservations et le vol `12171` sont bien restaurés.

### Cas 2 : Réservation conditionnelle d'un siège

```sql
START TRANSACTION;

SELECT COUNT(*) INTO @seat_taken
FROM t_reservation
WHERE vol_fk = 10 AND siege = '12A';

IF @seat_taken = 0 THEN
    INSERT INTO t_reservation (passager_fk, vol_fk, siege, prix)
    VALUES (5, 10, '12A', 250.00);

    COMMIT;
ELSE
    ROLLBACK;
END IF;
```

Explication :
Cette transaction sert à réserver le siège `'12A'` sur le vol `10` pour le passager `5` au prix de `250.00`, tout en évitant une double réservation sur le même siège :
- `START TRANSACTION;` ouvre la transaction.
- `SELECT COUNT(*) INTO @seat_taken ...` compte le nombre de réservations existantes pour le vol `10` et le siège `'12A'`, puis stocke ce nombre dans la variable `@seat_taken`.
- `IF @seat_taken = 0 THEN` : si le résultat vaut `0`, le siège est libre → on insère la nouvelle réservation dans `t_reservation` et on valide définitivement avec `COMMIT;`.
- `ELSE ROLLBACK;` : si le siège est déjà pris (`@seat_taken > 0`), aucune insertion n'est faite et `ROLLBACK;` annule la transaction.

Remarque : en MySQL, le bloc `IF ... THEN ... ELSE ... END IF;` doit être exécuté à l'intérieur d'une procédure stockée (ou la condition est gérée côté application). Pour éviter que deux utilisateurs réservent le même siège en même temps, on peut aussi ajouter `FOR UPDATE` sur le `SELECT` ou une contrainte `UNIQUE(vol_fk, siege)`.

## Conclusion

Ce projet m'a permis de parcourir l'ensemble du cycle de vie d'une base de données relationnelle, de la modélisation MERISE (MCD/MLD v1 et v2) jusqu'à l'administration avancée sous MySQL 8 et Docker : création du schéma avec contraintes d'intégrité, chargement massif via `LOAD DATA LOCAL INFILE` (plus de 5,45 millions de réservations), rédaction de 15 requêtes SQL variées, optimisation par index composites, gestion fine des utilisateurs/rôles et sécurisation des opérations critiques par des transactions.

Plusieurs difficultés concrètes m'ont fait progresser techniquement :
- **Absence de date dans les TSV (`date_vol`) :** j'ai dû adapter le MCD/MLD v2 en supprimant cet attribut, tout en documentant la limite induite (impossibilité de distinguer deux vols réels du même programme sur des jours différents, et tri limité à `heure_depart` dans R2).
- **Chemins `LOAD DATA` et montage Docker :** la cohérence entre le dossier local `src/Docker/scripts/`, le volume `./scripts:/scripts` et le double dossier créé lors de la décompression sous Windows (`exports_tsv_final/exports_tsv_final/`) m'a appris à documenter précisément l'arborescence pour rendre le projet reproductible.
- **Choix des index (`EXPLAIN`) :** j'ai constaté qu'un index sur `t_aeroport(nom)` ou un index simple sur `t_vol(heure_depart)` était ignoré par l'optimiseur MySQL ; seul l'index composite couvrant `(heure_depart, aeroport_depart_fk)` a permis de remplacer le scan complet par un parcours d'index (`Using index`), et `(compagnie_fk, heure_depart)` a éliminé `Using filesort` grâce au `Backward index scan`.
- **Rôles MySQL 8 :** j'ai compris l'importance de séparer les rôles (`r_*`) des comptes (`u_*`), d'attribuer les privilèges globaux (`CREATE USER`, `ROLE_ADMIN`) à l'administrateur, de limiter `UPDATE` à la colonne `siege` pour l'agent de comptoir, et surtout d'activer chaque rôle avec `SET DEFAULT ROLE` pour qu'il soit actif dès la connexion.
- **Transactions et SQL procédural :** j'ai distingué clairement le test sans perte de données (`ROLLBACK`) de la validation définitive (`COMMIT`) sur le cas 1, et appris que le bloc `IF ... THEN ... ELSE ... END IF;` du cas 2 doit être exécuté dans une procédure stockée (ou côté application) sous MySQL.

Avec du recul, j'ai bien réussi la partie chargement de données, l'optimisation vérifiée par les plans d'exécution et la séparation des droits. Pour aller plus loin en production, j'ajouterais une contrainte `UNIQUE(vol_fk, siege)` contre les doubles réservations concurrentes, une procédure stockée pour le cas 2, une gestion sécurisée des mots de passe hors du dépôt Git (variables d'environnement ou gestionnaire de secrets) et des jeux de données incluant une vraie date de vol.
Pendant ce projet j'avais des dificultés sur l'analyse des index et ses besoins. Au niveau des requêtes le REGEXP était le plus compliqué à comprendre. Pour les rôles il faut bien mettre default role

## Sources

1. [REGEXP](https://www.geeksforgeeks.org/mysql/mysql-regular-expressions-regexp/)
2. [REGEXP](https://www.datacamp.com/doc/mysql/mysql-regexp)
3. [MySQL syntax](https://www.w3schools.com/sql/)
4. [Rapport de l'autre élève](https://github.com/b1t3zzZ/P_DB_106/blob/main/Rapport_100%25.md)
5. [Création de l'user](https://www.datacamp.com/doc/mysql/mysql-grant)

### Utilisation de l'IA

J'ai utilisé un assistant IA comme aide à la compréhension, à la vérification et à la correction après l'évaluation à 80 %, sur les points suivants :
- **Analyse du retour d'évaluation à 80 % :** identifier précisément les incohérences entre mon rapport, mes scripts SQL et le cahier des charges.
- **Explications des requêtes SQL (C05) :** corriger et reformuler les explications techniques (effet des `RIGHT JOIN` sur les valeurs `NULL`, rôle de la jointure de R12, explication détaillée des expressions régulières R13 à R15).
- **Index (C06) :** j'ai vérifié moi-même les plans d'exécution avec `EXPLAIN` / `EXPLAIN ANALYZE` dans ma base MySQL pour choisir et valider des index composites adaptés aux deux requêtes ; l'IA m'a expliqué le fonctionnement des différents éléments et les erreurs que j'avais commises.
- **Utilisateurs et rôles (C07) :** j'ai corrigé moi-même la distinction entre rôles et comptes, ajouté les droits globaux de l'administrateur (`CREATE USER`, `ROLE_ADMIN`), restreint l'agent de comptoir à `UPDATE (siege)`, activé les rôles par défaut (`SET DEFAULT ROLE`) et testé les droits de chaque compte ; l'IA m'a expliqué le principe de chaque privilège et m'a signalé les erreurs que j'avais faites.
- **Transactions (C08) :** j'ai clarifié moi-même la distinction entre test (`ROLLBACK`) et validation (`COMMIT`) sur le cas 1 et rédigé l'explication du cas 2 ; l'IA m'a expliqué le fonctionnement de chaque étape et m'a indiqué les erreurs que j'avais commises.
- **Relecture :** corriger la formulation en français de certaines explications dans le rapport.
