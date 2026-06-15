-- ============================================================
-- Base de données : qcm_bdd  (version corrigée & améliorée)
-- Corrections :
--   - utf8 → utf8mb4 (support complet Unicode)
--   - Table `user`    : ajout rôle (admin/etudiant), created_at
--   - Table `access`  : FK correctes, réservé aux admins (CHECK)
--   - Table `tentatives` : FK vers user, datetime, score sur 100
--   - Table `historique_reponses` : détail par question par tentative
--   - Mot réservé `date` renommé `date_tentative`
--   - int(100) corrigé en int(11)
--   - Index utiles ajoutés
-- ============================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
CREATE DATABASE IF NOT EXISTS `qcm_bdd` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `qcm_bdd`;
START TRANSACTION;
SET time_zone = "+00:00";
SET NAMES utf8mb4;

-- ============================================================
-- Suppression des tables (ordre inverse des dépendances)
-- ============================================================
DROP TABLE IF EXISTS `historique_reponses`;
DROP TABLE IF EXISTS `tentatives`;
DROP TABLE IF EXISTS `access`;
DROP VIEW  IF EXISTS `v_qcm_correction`;
DROP TABLE IF EXISTS `reponses`;
DROP TABLE IF EXISTS `questions`;
DROP TABLE IF EXISTS `categories`;
DROP TABLE IF EXISTS `user`;

-- ============================================================
-- Table : user
-- Correction : utf8mb4, ajout role ENUM, created_at
-- ============================================================
CREATE TABLE `user` (
  `id_user`    INT(11)      NOT NULL AUTO_INCREMENT,
  `nom`        VARCHAR(30)  NOT NULL,
  `prenom`     VARCHAR(30)  NOT NULL,
  `mail`       VARCHAR(255) NOT NULL,
  `mdp`        VARCHAR(255) NOT NULL COMMENT 'Mot de passe hashé (bcrypt recommandé)',
  `role`       ENUM('etudiant','admin') NOT NULL DEFAULT 'etudiant',
  `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_user`),
  UNIQUE KEY `uk_mail` (`mail`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Table : categories
-- ============================================================
CREATE TABLE `categories` (
  `id_categorie` INT(11)      NOT NULL AUTO_INCREMENT,
  `nom`          VARCHAR(100) NOT NULL,
  PRIMARY KEY (`id_categorie`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `categories` (`id_categorie`, `nom`) VALUES
(1, 'Modélisation - Entité/Association'),
(2, 'Modèle Relationnel'),
(3, 'Normalisation'),
(4, 'Algèbre Relationnelle'),
(5, 'SQL - LDD et LMD'),
(6, 'SQL - Requêtes SELECT'),
(7, 'SQL - Fonctions et agrégats');

-- ============================================================
-- Table : questions
-- ============================================================
CREATE TABLE `questions` (
  `id_question`  INT(11)  NOT NULL AUTO_INCREMENT,
  `id_categorie` INT(11)  NOT NULL,
  `enonce`       TEXT     NOT NULL,
  `difficulte`   ENUM('facile','moyen','difficile') NOT NULL DEFAULT 'moyen',
  PRIMARY KEY (`id_question`),
  KEY `fk_questions_categorie` (`id_categorie`),
  CONSTRAINT `fk_questions_categorie`
    FOREIGN KEY (`id_categorie`) REFERENCES `categories` (`id_categorie`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- (données inchangées — coller ici le bloc INSERT original)
INSERT INTO `questions` (`id_question`, `id_categorie`, `enonce`, `difficulte`) VALUES
(1, 1, 'Qui a formalisé le modèle Entité-Association (EA) en 1976 ?', 'facile'),
(2, 1, 'Qu\'est-ce qu\'une entité dans le modèle EA ?', 'facile'),
(3, 1, 'Qu\'est-ce qu\'un attribut multi-valué ?', 'moyen'),
(4, 1, 'Que représente la cardinalité (0,N) dans un MCD ?', 'moyen'),
(5, 1, 'Qu\'est-ce qu\'une association réflexive ?', 'moyen'),
(6, 1, 'Qu\'est-ce qu\'une association n-aire ?', 'moyen'),
(7, 1, 'Qu\'est-ce qu\'un identifiant (clé) dans le modèle EA ?', 'facile'),
(8, 1, 'Un attribut composé est :', 'moyen'),
(9, 1, 'La cardinalité (1,1) signifie que l\'entité :', 'moyen'),
(10, 1, 'Dans le MCD, une association peut-elle avoir des attributs ?', 'facile'),
(11, 2, 'Qui a proposé le modèle relationnel à la fin des années 1960 ?', 'facile'),
(12, 2, 'Le "degré" d\'une relation correspond à :', 'moyen'),
(13, 2, 'La "cardinalité" d\'une relation correspond à :', 'moyen'),
(14, 2, 'Dans le modèle relationnel, un tuple correspond à :', 'facile'),
(15, 2, 'Lors d\'une association (1,N)-(1,1) entre Personne et Voiture, comment se traduit-elle en modèle relationnel ?', 'difficile'),
(16, 2, 'Pour une association (N,N), le modèle relationnel génère :', 'moyen'),
(17, 2, 'Dans un schéma relationnel, le symbole # devant un attribut signifie :', 'facile'),
(18, 2, 'Quelle est la différence entre un attribut et un champ ?', 'facile'),
(19, 2, 'Une clé primaire composite est :', 'moyen'),
(20, 2, 'Dans le modèle relationnel, "domaine" d\'un attribut désigne :', 'moyen'),
(21, 3, 'Que signifie X → Y (dépendance fonctionnelle) ?', 'moyen'),
(22, 3, 'Une relation est en 1NF si :', 'facile'),
(23, 3, 'Une relation est en 2NF si :', 'moyen'),
(24, 3, 'Une relation est en 3NF si :', 'moyen'),
(25, 3, 'Voiture(n°veh, marque, type, puissance, couleur). Si type → marque et type → puissance, la relation est :', 'difficile'),
(26, 3, 'Quel axiome d\'Armstrong permet de déduire : si X → Y et Y → Z, alors X → Z ?', 'difficile'),
(27, 3, 'L\'axiome d\'augmentation stipule :', 'difficile'),
(28, 3, 'Fournisseur(nom, article, adresse, prix) avec clé (nom, article) et nom → adresse. Pourquoi n\'est-ce pas en 2NF ?', 'difficile'),
(29, 3, 'La couverture minimale d\'un ensemble de DF est :', 'difficile'),
(30, 3, 'La décomposition en 3NF garantit :', 'moyen'),
(31, 4, 'L\'opération de projection dans l\'algèbre relationnelle permet de :', 'facile'),
(32, 4, 'L\'opération de restriction (sélection) permet de :', 'facile'),
(33, 4, 'La jointure naturelle est :', 'moyen'),
(34, 4, 'La thêta-jointure (θ-jointure) est :', 'moyen'),
(35, 4, 'L\'union de deux relations R1 et R2 exige que :', 'moyen'),
(36, 4, 'Le produit cartésien R1 × R2 produit une relation dont le schéma est :', 'moyen'),
(37, 4, 'La notation σQ(R) désigne :', 'moyen'),
(38, 4, 'La notation πA1,A2(R) désigne :', 'moyen'),
(39, 4, 'L\'opération de division R1 ÷ R2 est possible si :', 'difficile'),
(40, 4, 'L\'intersection de Avion1 et Avion2 retourne :', 'facile'),
(41, 5, 'Que signifie LDD en SQL ?', 'facile'),
(42, 5, 'Quelle commande SQL permet de créer une table ?', 'facile'),
(43, 5, 'Quelle commande SQL permet de supprimer une table ?', 'facile'),
(44, 5, 'Quelle commande SQL permet d\'ajouter une colonne à une table existante ?', 'moyen'),
(45, 5, 'Quelle commande SQL permet d\'insérer des données dans une table ?', 'facile'),
(46, 5, 'Quelle commande SQL permet de modifier des données existantes ?', 'facile'),
(47, 5, 'Quelle commande SQL supprime des lignes dans une table ?', 'facile'),
(48, 5, 'Comment déclarer une clé primaire dans un CREATE TABLE ?', 'moyen'),
(49, 5, 'Comment déclarer une clé étrangère dans un CREATE TABLE ?', 'moyen'),
(50, 5, 'Que fait la commande RENAME BUVEURS TO PERSONNES ?', 'facile'),
(51, 6, 'Quelle clause SQL correspond à la RESTRICTION en algèbre relationnelle ?', 'moyen'),
(52, 6, 'Quelle clause SQL correspond à la PROJECTION en algèbre relationnelle ?', 'moyen'),
(53, 6, 'Que fait SELECT DISTINCT ?', 'facile'),
(54, 6, 'Quelle est la syntaxe correcte pour tester si un attribut est NULL ?', 'moyen'),
(55, 6, 'L\'opérateur LIKE avec le motif \'B%\' signifie :', 'facile'),
(56, 6, 'L\'opérateur BETWEEN 40 AND 50 sélectionne :', 'facile'),
(57, 6, 'L\'opérateur IN permet de :', 'facile'),
(58, 6, 'Quelle clause trie les résultats dans une requête SQL ?', 'facile'),
(59, 6, 'ORDER BY CRU ASC, NV DESC signifie :', 'moyen'),
(60, 6, 'L\'opérateur EXISTS dans une sous-requête retourne vrai si :', 'moyen'),
(61, 6, 'L\'opérateur ANY dans une comparaison signifie :', 'moyen'),
(62, 6, 'L\'opérateur ALL dans une comparaison signifie :', 'moyen'),
(63, 6, 'La commande UNION entre deux SELECT retourne :', 'moyen'),
(64, 6, 'La commande INTERSECT entre deux SELECT retourne :', 'moyen'),
(65, 6, 'Quelle est l\'ordre d\'évaluation des clauses SQL ?', 'difficile'),
(66, 7, 'Quelle fonction SQL calcule la moyenne d\'une colonne ?', 'facile'),
(67, 7, 'La clause GROUP BY sert à :', 'moyen'),
(68, 7, 'La clause HAVING sert à :', 'moyen'),
(69, 7, 'Quelle requête compte le nombre de lignes dans une table ABUS ?', 'facile'),
(70, 7, 'Quelle est la différence entre WHERE et HAVING ?', 'difficile'),
(71, 7, 'Que retourne MIN(DEGRE) ?', 'facile'),
(72, 7, 'Que retourne SUM(QTE) ?', 'facile'),
(73, 7, 'La requête : SELECT CRU, AVG(DEGRE) FROM VINS GROUP BY CRU retourne :', 'moyen'),
(74, 7, 'Que fait HAVING COUNT(*) > 100 ?', 'moyen'),
(75, 7, 'Dans la requête Q6 du cours : SELECT CRU, AVG(DEGRE), MIN(DEGRE) FROM VINS WHERE MILLESIME = 1994 GROUP BY CRU HAVING MIN(DEGRE) > 12, que fait la clause WHERE ?', 'difficile'),
(76, 6, 'Quelle est la différence entre DELETE FROM DOC et DELETE FROM DOC WHERE NumDoc = 20 ?', 'moyen'),
(77, 5, 'Que fait ALTER TABLE ABUS MODIFY (QTE NUMBER(8,2)) ?', 'moyen'),
(78, 6, 'Dans la requête Q11, l\'opérateur > ANY signifie :', 'difficile'),
(79, 6, 'UPDATE MED SET PRIX = PRIX*1.1 WHERE NomMed LIKE \'%Antibio%\' fait :', 'moyen'),
(80, 5, 'Quel est le rôle du LMD (Langage de Manipulation de Données) ?', 'facile'),
(81, 1, 'Dans le MCD de l\'exercice assurance, combien d\'entités sont modélisées ?', 'moyen'),
(82, 2, 'Dans le modèle relationnel de l\'exercice assurance, la table Sinistre contient :', 'difficile'),
(83, 4, 'L\'expression algébrique π(NumAvion, Type, Capacité)(σ[Capacite > 100](Avion)) signifie :', 'difficile'),
(84, 6, 'Dans le schéma VINS/BUVEURS, que retourne : SELECT DISTINCT NOM FROM BUVEURS B, VINS V, ABUS WHERE B.NB = ABUS.NB AND ABUS.NV = V.NV AND CRU = \'BEAUJOLAIS\' AND MILLESIME IN (1997, 1998) ?', 'difficile'),
(85, 3, 'R (UtilisateurID, Nom, Prénom, AdresseEmail, Login, Passwd, ServeurMail). La clé de cette relation est :', 'difficile'),
(86, 4, 'Une jointure est équivalente à :', 'moyen'),
(87, 5, 'Peut-on insérer uniquement certaines colonnes avec INSERT INTO ?', 'moyen'),
(88, 6, 'Quelle solution parmi les 3 suivantes est correcte pour obtenir les noms des buveurs ayant bu du Chablis ?', 'difficile'),
(89, 4, 'Avion1 - Avion2 retourne :', 'moyen'),
(90, 2, 'Qu\'est-ce qu\'une vue (VIEW) en SQL ?', 'moyen'),
(91, 5, 'Quel est le type SQL adapté pour stocker une chaîne de caractères de longueur variable ?', 'facile'),
(92, 3, 'L\'axiome de réflexivité stipule :', 'difficile'),
(93, 3, 'L\'axiome d\'union stipule :', 'difficile'),
(94, 1, 'Dans un MCD, quelle cardinalité traduit une relation obligatoire d\'un côté ?', 'moyen'),
(95, 6, 'Que se passe-t-il si on omet la clause WHERE dans un DELETE FROM DOC ?', 'moyen'),
(96, 7, 'Peut-on utiliser une fonction d\'agrégat (COUNT, SUM...) directement dans une clause WHERE ?', 'difficile'),
(97, 5, 'Que fait ALTER TABLE ABUS DROP (QTE) ?', 'moyen'),
(98, 2, 'Qu\'est-ce que le MLD (Modèle Logique de Données) ?', 'moyen'),
(99, 6, 'Dans SQL, NOT IN fonctionne comme :', 'moyen'),
(100, 5, 'SQL3 (par rapport à SQL1/SQL2) apporte :', 'difficile');

-- ============================================================
-- Table : reponses
-- ============================================================
CREATE TABLE `reponses` (
  `id_reponse`  INT(11)     NOT NULL AUTO_INCREMENT,
  `id_question` INT(11)     NOT NULL,
  `texte`       TEXT        NOT NULL,
  `est_correcte` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_reponse`),
  KEY `fk_reponses_question` (`id_question`),
  CONSTRAINT `fk_reponses_question`
    FOREIGN KEY (`id_question`) REFERENCES `questions` (`id_question`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- (données inchangées — coller ici le bloc INSERT original des réponses)
INSERT INTO `reponses` (`id_reponse`, `id_question`, `texte`, `est_correcte`) VALUES
(1, 1, 'E.F. Codd', 0),(2, 1, 'P. Chen', 1),(3, 1, 'Edgar Dijkstra', 0),(4, 1, 'James Martin', 0),
(5, 2, 'Une colonne d\'une table', 0),(6, 2, 'Un objet du monde réel identifiable que l\'on souhaite représenter', 1),(7, 2, 'Une contrainte d\'intégrité', 0),(8, 2, 'Une opération algébrique', 0),
(9, 3, 'Un attribut qui n\'a aucune valeur', 0),(10, 3, 'Un attribut composé de plusieurs sous-attributs', 0),(11, 3, 'Un attribut pouvant avoir plus d\'une valeur', 1),(12, 3, 'Un attribut clé primaire', 0),
(13, 4, 'L\'entité participe au moins une fois et au plus N fois', 0),(14, 4, 'L\'entité peut ne pas participer ou participer N fois', 1),(15, 4, 'L\'entité participe exactement N fois', 0),(16, 4, 'L\'entité ne participe jamais', 0),
(17, 5, 'Une association entre deux entités différentes', 0),(18, 5, 'Une association qui lie une entité avec elle-même', 1),(19, 5, 'Une association sans attributs', 0),(20, 5, 'Une association de cardinalité (1,1)', 0),
(21, 6, 'Une association reliant exactement 2 entités', 0),(22, 6, 'Une association reliant plus de deux entités', 1),(23, 6, 'Une association sans cardinalité', 0),(24, 6, 'Une association réflexive', 0),
(25, 7, 'Un attribut qui décrit une propriété de l\'entité', 0),(26, 7, 'Un attribut ou ensemble d\'attributs permettant d\'identifier une entité de façon unique', 1),(27, 7, 'Un attribut facultatif', 0),(28, 7, 'Un attribut qui peut prendre plusieurs valeurs', 0),
(29, 8, 'Un attribut ne pouvant prendre qu\'une seule valeur', 0),(30, 8, 'Un attribut constitué d\'un groupe d\'attributs', 1),(31, 8, 'Un attribut clé', 0),(32, 8, 'Un attribut multi-valué', 0),
(33, 9, 'Peut ne pas participer à l\'association', 0),(34, 9, 'Participe exactement une fois à l\'association', 1),(35, 9, 'Participe au moins deux fois', 0),(36, 9, 'N\'a pas de contrainte de participation', 0),
(37, 10, 'Non, jamais', 0),(38, 10, 'Oui, toujours', 0),(39, 10, 'Oui, une association peut avoir des attributs (propriétés)', 1),(40, 10, 'Seulement si la cardinalité est (1,N)', 0),
(41, 11, 'P. Chen', 0),(42, 11, 'Edgar Frank Codd (IBM)', 1),(43, 11, 'Donald Knuth', 0),(44, 11, 'Alan Turing', 0),
(45, 12, 'Le nombre de tuples', 0),(46, 12, 'Le nombre d\'attributs', 1),(47, 12, 'Le nombre de clés étrangères', 0),(48, 12, 'Le nombre de tables', 0),
(49, 13, 'Le nombre d\'attributs', 0),(50, 13, 'Le nombre de tuples (lignes)', 1),(51, 13, 'Le nombre de clés primaires', 0),(52, 13, 'Le nombre de jointures possibles', 0),
(53, 14, 'Une colonne de la table', 0),(54, 14, 'Une ligne (n-uplet) de la table', 1),(55, 14, 'Une clé étrangère', 0),(56, 14, 'Une contrainte d\'intégrité', 0),
(57, 15, 'La clé de Personne migre dans Voiture', 0),(58, 15, 'La clé de Voiture migre dans Personne', 0),(59, 15, 'La clé de la table "côté 1" (Personne) migre dans la table "côté N" (Voiture)', 1),(60, 15, 'Une table intermédiaire est créée', 0),
(61, 16, 'Une seule table avec toutes les colonnes', 0),(62, 16, 'Deux tables uniquement', 0),(63, 16, 'Une table intermédiaire contenant les clés étrangères des deux entités', 1),(64, 16, 'Aucune table supplémentaire', 0),
(65, 17, 'Clé primaire', 0),(66, 17, 'Clé étrangère', 1),(67, 17, 'Attribut facultatif', 0),(68, 17, 'Attribut multi-valué', 0),
(69, 18, 'Un attribut est conceptuel (MCD), un champ est physique (table SQL)', 1),(70, 18, 'Un champ est conceptuel, un attribut est physique', 0),(71, 18, 'Ils sont toujours identiques', 0),(72, 18, 'Un attribut ne peut pas être clé, un champ si', 0),
(73, 19, 'Une clé constituée d\'un seul attribut', 0),(74, 19, 'Une clé constituée de plusieurs attributs', 1),(75, 19, 'Une clé étrangère', 0),(76, 19, 'Une clé sans contrainte d\'unicité', 0),
(77, 20, 'Le nom de la table', 0),(78, 20, 'L\'ensemble des valeurs possibles que peut prendre l\'attribut', 1),(79, 20, 'Le nombre de lignes de la table', 0),(80, 20, 'La liste des clés étrangères', 0),
(81, 21, 'Y détermine X de façon unique', 0),(82, 21, 'À partir de toute valeur de X, on peut déterminer une valeur unique de Y', 1),(83, 21, 'X et Y sont indépendants', 0),(84, 21, 'X et Y sont identiques', 0),
(85, 22, 'Tout attribut contient une valeur atomique (unique)', 1),(86, 22, 'Aucune dépendance partielle n\'existe', 0),(87, 22, 'Il n\'y a pas de dépendance transitive', 0),(88, 22, 'La clé est simple', 0),
(89, 23, 'Elle est en 1NF et sans dépendance transitive', 0),(90, 23, 'Elle est en 1NF et aucune partie de la clé ne détermine un attribut non-clé', 1),(91, 23, 'Tous les attributs sont atomiques', 0),(92, 23, 'Elle n\'a qu\'un seul attribut clé', 0),
(93, 24, 'Elle est en 1NF uniquement', 0),(94, 24, 'Elle est en 2NF et il n\'existe pas de dépendances entre attributs non-clés', 1),(95, 24, 'Tous les attributs dépendent partiellement de la clé', 0),(96, 24, 'Elle est en 2NF et possède une clé composite', 0),
(97, 25, 'En 3NF', 0),(98, 25, 'Pas en 3NF car des attributs non-clés dépendent d\'un autre attribut non-clé', 1),(99, 25, 'Pas en 1NF', 0),(100, 25, 'Pas en 2NF', 0),
(101, 26, 'Augmentation', 0),(102, 26, 'Réflexivité', 0),(103, 26, 'Transitivité', 1),(104, 26, 'Union', 0),
(105, 27, 'Si X → Y et Y → Z, alors X → Z', 0),(106, 27, 'Si X → Y, alors XZ → Y', 1),(107, 27, 'Si X contient Y, alors X → Y', 0),(108, 27, 'Si X → Y et X → Z, alors X → YZ', 0),
(109, 28, 'Parce que l\'adresse ne dépend pas de la clé', 0),(110, 28, 'Parce qu\'une partie de la clé (nom) détermine un attribut non-clé (adresse)', 1),(111, 28, 'Parce qu\'il y a une dépendance transitive', 0),(112, 28, 'Parce que les valeurs ne sont pas atomiques', 0),
(113, 29, 'L\'ensemble de toutes les DF possibles', 0),(114, 29, 'Un ensemble de DF dont aucune n\'est déduite par les axiomes d\'Armstrong à partir des autres', 1),(115, 29, 'L\'ensemble des DF non transitives uniquement', 0),(116, 29, 'L\'ensemble des DF impliquant la clé primaire', 0),
(117, 30, 'La perte des dépendances fonctionnelles', 0),(118, 30, 'L\'absence totale de redondances', 0),(119, 30, 'Pas de perte de dépendances et pas de perte d\'informations', 1),(120, 30, 'Une seule table résultante', 0),
(121, 31, 'Sélectionner des lignes selon un critère', 0),(122, 31, 'Sélectionner un sous-ensemble de colonnes et supprimer les doublons', 1),(123, 31, 'Fusionner deux tables', 0),(124, 31, 'Calculer un produit cartésien', 0),
(125, 32, 'Sélectionner des colonnes', 0),(126, 32, 'Obtenir les tuples d\'une relation satisfaisant un critère Q', 1),(127, 32, 'Combiner deux relations', 0),(128, 32, 'Supprimer des doublons', 0),
(129, 33, 'Un produit cartésien sans condition', 0),(130, 33, 'Une jointure sur des attributs de même nom et de même valeur', 1),(131, 33, 'Une jointure avec une condition de comparaison quelconque', 0),(132, 33, 'Une division de deux relations', 0),
(133, 34, 'Un produit cartésien suivi d\'une restriction sur un critère de comparaison d\'attributs', 1),(134, 34, 'Une jointure sur des attributs de même nom uniquement', 0),(135, 34, 'Une jointure sans condition', 0),(136, 34, 'Une union de deux relations', 0),
(137, 35, 'R1 et R2 aient des schémas compatibles (même nombre et type d\'attributs)', 1),(138, 35, 'R1 et R2 aient le même nombre de tuples', 0),(139, 35, 'R1 et R2 aient une clé commune', 0),(140, 35, 'R1 soit incluse dans R2', 0),
(141, 36, 'Le schéma de R1 uniquement', 0),(142, 36, 'La concaténation des schémas de R1 et R2', 1),(143, 36, 'L\'intersection des schémas de R1 et R2', 0),(144, 36, 'Un schéma vide', 0),
(145, 37, 'La projection de R sur l\'attribut Q', 0),(146, 37, 'La restriction de la relation R selon la condition Q', 1),(147, 37, 'La jointure de R avec lui-même', 0),(148, 37, 'Le produit cartésien de R', 0),
(149, 38, 'La restriction de R sur les attributs A1 et A2', 0),(150, 38, 'La projection de R sur les attributs A1 et A2', 1),(151, 38, 'La jointure de R avec A1 et A2', 0),(152, 38, 'L\'union de R avec A1 et A2', 0),
(153, 39, 'R1 et R2 aient le même schéma', 0),(154, 39, 'Le schéma de R2 soit inclus dans celui de R1', 1),(155, 39, 'R1 soit incluse dans R2', 0),(156, 39, 'R1 et R2 aient une clé commune', 0),
(157, 40, 'Tous les tuples présents dans Avion1 ou Avion2', 0),(158, 40, 'Les tuples présents à la fois dans Avion1 et Avion2', 1),(159, 40, 'Les tuples présents dans Avion1 mais pas dans Avion2', 0),(160, 40, 'Le produit cartésien de Avion1 et Avion2', 0),
(161, 41, 'Langage de Définition de Données', 1),(162, 41, 'Langage de Destruction de Données', 0),(163, 41, 'Langage de Description de Domaines', 0),(164, 41, 'Langage de Distribution de Données', 0),
(165, 42, 'ALTER TABLE', 0),(166, 42, 'CREATE TABLE', 1),(167, 42, 'INSERT TABLE', 0),(168, 42, 'MAKE TABLE', 0),
(169, 43, 'DELETE TABLE', 0),(170, 43, 'REMOVE TABLE', 0),(171, 43, 'DROP TABLE', 1),(172, 43, 'TRUNCATE TABLE', 0),
(173, 44, 'CREATE TABLE ... ADD COLUMN', 0),(174, 44, 'ALTER TABLE ... ADD', 1),(175, 44, 'INSERT COLUMN INTO', 0),(176, 44, 'MODIFY TABLE ... ADD', 0),
(177, 45, 'INSERT INTO', 1),(178, 45, 'ADD INTO', 0),(179, 45, 'PUSH INTO', 0),(180, 45, 'SET INTO', 0),
(181, 46, 'MODIFY', 0),(182, 46, 'CHANGE', 0),(183, 46, 'UPDATE ... SET ...', 1),(184, 46, 'EDIT', 0),
(185, 47, 'REMOVE FROM', 0),(186, 47, 'DROP FROM', 0),(187, 47, 'DELETE FROM', 1),(188, 47, 'ERASE FROM', 0),
(189, 48, 'KEY PRIMARY (colonne)', 0),(190, 48, 'PRIMARY KEY (colonne)', 1),(191, 48, 'CONSTRAINT PRIMARY (colonne)', 0),(192, 48, 'UNIQUE KEY (colonne)', 0),
(193, 49, 'FOREIGN KEY (col) REFERENCES table(col)', 1),(194, 49, 'EXTERNAL KEY (col) FROM table', 0),(195, 49, 'REFERENCES KEY (col) TO table', 0),(196, 49, 'LINK KEY (col) table(col)', 0),
(197, 50, 'Copie la table BUVEURS dans PERSONNES', 0),(198, 50, 'Renomme la table BUVEURS en PERSONNES', 1),(199, 50, 'Supprime la table BUVEURS', 0),(200, 50, 'Fusionne BUVEURS et PERSONNES', 0),
(201, 51, 'SELECT', 0),(202, 51, 'FROM', 0),(203, 51, 'WHERE', 1),(204, 51, 'GROUP BY', 0),
(205, 52, 'FROM', 0),(206, 52, 'WHERE', 0),(207, 52, 'SELECT', 1),(208, 52, 'ORDER BY', 0),
(209, 53, 'Sélectionne une colonne distincte des autres', 0),(210, 53, 'Élimine les doublons du résultat', 1),(211, 53, 'Trie les résultats par ordre croissant', 0),(212, 53, 'Filtre les valeurs NULL', 0),
(213, 54, 'WHERE attribut = NULL', 0),(214, 54, 'WHERE attribut IS NULL', 1),(215, 54, 'WHERE attribut == NULL', 0),(216, 54, 'WHERE attribut EQUALS NULL', 0),
(217, 55, 'Les valeurs contenant B suivi d\'exactement un caractère', 0),(218, 55, 'Les valeurs commençant par B suivies de n\'importe quels caractères', 1),(219, 55, 'Les valeurs se terminant par B', 0),(220, 55, 'Les valeurs égales à B', 0),
(221, 56, 'Les valeurs strictement supérieures à 40 et inférieures à 50', 0),(222, 56, 'Les valeurs comprises entre 40 et 50 inclus', 1),(223, 56, 'Les valeurs égales à 40 ou 50 uniquement', 0),(224, 56, 'Les valeurs supérieures à 40', 0),
(225, 57, 'Vérifier si une valeur appartient à une liste', 1),(226, 57, 'Vérifier si une valeur est NULL', 0),(227, 57, 'Réaliser une jointure', 0),(228, 57, 'Trier des résultats', 0),
(229, 58, 'GROUP BY', 0),(230, 58, 'SORT BY', 0),(231, 58, 'ORDER BY', 1),(232, 58, 'HAVING', 0),
(233, 59, 'Tri par CRU décroissant puis NV croissant', 0),(234, 59, 'Tri par CRU croissant puis NV décroissant', 1),(235, 59, 'Tri par NV uniquement', 0),(236, 59, 'Tri aléatoire', 0),
(237, 60, 'La sous-requête retourne exactement une ligne', 0),(238, 60, 'La sous-requête retourne au moins une ligne', 1),(239, 60, 'La sous-requête retourne aucune ligne', 0),(240, 60, 'La sous-requête retourne toutes les lignes', 0),
(241, 61, 'La condition doit être vraie pour TOUTES les valeurs retournées', 0),(242, 61, 'La condition doit être vraie pour AU MOINS UNE valeur retournée', 1),(243, 61, 'La condition doit être vraie pour aucune valeur', 0),(244, 61, 'Identique à ALL', 0),
(245, 62, 'La condition doit être vraie pour au moins une valeur', 0),(246, 62, 'La condition doit être vraie pour toutes les valeurs retournées', 1),(247, 62, 'La condition porte sur la valeur nulle', 0),(248, 62, 'Identique à SOME', 0),
(249, 63, 'L\'intersection des deux résultats', 0),(250, 63, 'La différence des deux résultats', 0),(251, 63, 'Tous les tuples des deux résultats sans doublons', 1),(252, 63, 'Le produit cartésien des deux résultats', 0),
(253, 64, 'Tous les tuples de la première requête uniquement', 0),(254, 64, 'Les tuples communs aux deux requêtes', 1),(255, 64, 'Tous les tuples des deux requêtes', 0),(256, 64, 'Les tuples de la première absents de la seconde', 0),
(257, 65, 'SELECT → FROM → WHERE → GROUP BY → HAVING → ORDER BY', 0),(258, 65, 'FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY', 1),(259, 65, 'WHERE → FROM → SELECT → GROUP BY → HAVING → ORDER BY', 0),(260, 65, 'FROM → SELECT → WHERE → GROUP BY → HAVING → ORDER BY', 0),
(261, 66, 'SUM()', 0),(262, 66, 'AVG()', 1),(263, 66, 'MEAN()', 0),(264, 66, 'MED()', 0),
(265, 67, 'Trier les résultats', 0),(266, 67, 'Regrouper les tuples selon les valeurs d\'un ou plusieurs attributs', 1),(267, 67, 'Filtrer les résultats avant agrégation', 0),(268, 67, 'Supprimer les doublons', 0),
(269, 68, 'Filtrer les lignes avant GROUP BY', 0),(270, 68, 'Filtrer les groupes après GROUP BY', 1),(271, 68, 'Remplacer la clause WHERE', 0),(272, 68, 'Trier les groupes', 0),
(273, 69, 'SELECT SUM(*) FROM ABUS', 0),(274, 69, 'SELECT COUNT(*) FROM ABUS', 1),(275, 69, 'SELECT NUMBER(*) FROM ABUS', 0),(276, 69, 'SELECT TOTAL(*) FROM ABUS', 0),
(277, 70, 'Aucune différence, ils sont interchangeables', 0),(278, 70, 'WHERE filtre les lignes avant l\'agrégation, HAVING filtre les groupes après', 1),(279, 70, 'HAVING filtre avant l\'agrégation, WHERE filtre après', 0),(280, 70, 'WHERE s\'utilise uniquement avec GROUP BY', 0),
(281, 71, 'La valeur maximale de la colonne DEGRE', 0),(282, 71, 'La valeur minimale de la colonne DEGRE', 1),(283, 71, 'La somme des valeurs de DEGRE', 0),(284, 71, 'La moyenne des valeurs de DEGRE', 0),
(285, 72, 'Le nombre de lignes ayant une valeur QTE', 0),(286, 72, 'La valeur maximale de QTE', 0),(287, 72, 'La somme de toutes les valeurs de QTE', 1),(288, 72, 'La moyenne de QTE', 0),
(289, 73, 'Le degré moyen de tous les vins confondus', 0),(290, 73, 'Le degré moyen pour chaque cru', 1),(291, 73, 'Le nombre de vins par cru', 0),(292, 73, 'La liste de tous les degrés', 0),
(293, 74, 'Filtre les lignes ayant plus de 100 caractères', 0),(294, 74, 'Conserve uniquement les groupes contenant plus de 100 enregistrements', 1),(295, 74, 'Limite le résultat à 100 lignes', 0),(296, 74, 'Compte les lignes supérieures à 100', 0),
(297, 75, 'Filtre les groupes après agrégation', 0),(298, 75, 'Restreint les lignes analysées aux vins de millésime 1994 avant le GROUP BY', 1),(299, 75, 'Remplace la clause HAVING', 0),(300, 75, 'Sélectionne les colonnes à afficher', 0),
(301, 76, 'Aucune différence', 0),(302, 76, 'La première supprime tous les docteurs, la seconde supprime uniquement le docteur numéro 20', 1),(303, 76, 'La première supprime la table, la seconde supprime une colonne', 0),(304, 76, 'La seconde est invalide sans GROUP BY', 0),
(305, 77, 'Ajoute une nouvelle colonne QTE', 0),(306, 77, 'Modifie le type de la colonne QTE dans la table ABUS', 1),(307, 77, 'Supprime la colonne QTE', 0),(308, 77, 'Renomme la colonne QTE', 0),
(309, 78, 'La quantité est supérieure à la quantité maximale des buveurs de Tokyo', 0),(310, 78, 'La quantité est supérieure à au moins une des quantités des buveurs de Tokyo', 1),(311, 78, 'La quantité est inférieure à toutes les quantités de Tokyo', 0),(312, 78, 'La quantité est égale à une quantité de Tokyo', 0),
(313, 79, 'Supprime tous les médicaments contenant Antibio', 0),(314, 79, 'Augmente de 10% le prix des médicaments dont le nom contient \'Antibio\'', 1),(315, 79, 'Sélectionne les médicaments Antibio', 0),(316, 79, 'Insère un médicament Antibio', 0),
(317, 80, 'Créer et modifier la structure des tables', 0),(318, 80, 'Permettre les opérations SELECT, INSERT, UPDATE, DELETE sur les données', 1),(319, 80, 'Gérer les droits d\'accès', 0),(320, 80, 'Définir les vues', 0),
(321, 81, '4', 0),(322, 81, '5', 0),(323, 81, '6', 1),(324, 81, '7', 0),
(325, 82, 'N°SS, N°SS-Tiers, date, lieu', 1),(326, 82, 'N°SS, N°Contrat, date, lieu', 0),(327, 82, 'N°SS-Tiers, date, compagnie', 0),(328, 82, 'N°Contrat, date, N°SS-Agent', 0),
(329, 83, 'Tous les avions de capacité inférieure à 100', 0),(330, 83, 'Les numéros, types et capacités des avions de capacité supérieure à 100', 1),(331, 83, 'La somme des capacités des avions', 0),(332, 83, 'Le produit cartésien de Avion avec lui-même', 0),
(333, 84, 'Tous les vins Beaujolais', 0),(334, 84, 'Les noms des buveurs ayant bu des Beaujolais de 1997 ou 1998', 1),(335, 84, 'Le nombre de buveurs de Beaujolais', 0),(336, 84, 'Les vins bus par des buveurs en 1997', 0),
(337, 85, 'UtilisateurID', 0),(338, 85, 'AdresseEmail', 1),(339, 85, '(Login, Passwd)', 0),(340, 85, '(UtilisateurID, ServeurMail)', 0),
(341, 86, 'Une projection suivie d\'une union', 0),(342, 86, 'Un produit cartésien suivi d\'une restriction sur un critère', 1),(343, 86, 'Une division de deux relations', 0),(344, 86, 'Une union suivie d\'une intersection', 0),
(345, 87, 'Non, toutes les colonnes doivent être renseignées', 0),(346, 87, 'Oui, en spécifiant les noms de colonnes entre parenthèses après le nom de la table', 1),(347, 87, 'Oui, mais seulement pour les colonnes avec des valeurs par défaut', 0),(348, 87, 'Non, INSERT n\'accepte pas de liste de colonnes', 0),
(349, 88, 'Uniquement la jointure directe (Solution 1)', 0),(350, 88, 'Uniquement la sous-requête avec IN (Solution 2)', 0),(351, 88, 'Uniquement les sous-requêtes imbriquées (Solution 3)', 0),(352, 88, 'Les trois solutions (jointure, IN, sous-requêtes imbriquées) sont correctes', 1),
(353, 89, 'Les tuples présents dans Avion2 mais pas dans Avion1', 0),(354, 89, 'Les tuples présents dans Avion1 mais pas dans Avion2', 1),(355, 89, 'L\'union des deux tables', 0),(356, 89, 'L\'intersection des deux tables', 0),
(357, 90, 'Une table physique stockée sur le disque', 0),(358, 90, 'Une table virtuelle définie par une requête SELECT', 1),(359, 90, 'Une copie d\'une table existante', 0),(360, 90, 'Un index sur une table', 0),
(361, 91, 'INTEGER', 0),(362, 91, 'DATE', 0),(363, 91, 'VARCHAR', 1),(364, 91, 'BOOLEAN', 0),
(365, 92, 'Si X → Y et Y → Z, alors X → Z', 0),(366, 92, 'Si X contient Y, alors X → Y', 1),(367, 92, 'Si X → Y, alors XZ → Y', 0),(368, 92, 'Si X → Y et X → Z, alors X → YZ', 0),
(369, 93, 'Si X contient Y, alors X → Y', 0),(370, 93, 'Si X → Y et X → Z, alors X → YZ', 1),(371, 93, 'Si X → Y, alors XZ → Y', 0),(372, 93, 'Si X → Y et Y → Z, alors X → Z', 0),
(373, 94, '(0,N)', 0),(374, 94, '(0,1)', 0),(375, 94, '(1,1) ou (1,N) (minimum = 1)', 1),(376, 94, 'Aucune cardinalité ne traduit une obligation', 0),
(377, 95, 'La requête est invalide', 0),(378, 95, 'Seule la première ligne est supprimée', 0),(379, 95, 'Toutes les lignes de la table DOC sont supprimées', 1),(380, 95, 'La table DOC est supprimée', 0),
(381, 96, 'Oui, sans restriction', 0),(382, 96, 'Non, les fonctions d\'agrégat dans les conditions de filtrage sur les groupes s\'utilisent dans HAVING', 1),(383, 96, 'Oui, mais uniquement COUNT', 0),(384, 96, 'Oui, mais uniquement avec GROUP BY dans la même clause', 0),
(385, 97, 'Supprime la table ABUS', 0),(386, 97, 'Supprime la colonne QTE de la table ABUS', 1),(387, 97, 'Modifie le type de QTE', 0),(388, 97, 'Ajoute une contrainte sur QTE', 0),
(389, 98, 'Le diagramme EA (conceptuel)', 0),(390, 98, 'La traduction du MCD en tables relationnelles', 1),(391, 98, 'Le code SQL final', 0),(392, 98, 'Le modèle physique de stockage', 0),
(393, 99, 'L\'intersection avec la liste', 0),(394, 99, 'L\'exclusion de la liste (inverse de IN)', 1),(395, 99, 'La négation de EXISTS', 0),(396, 99, 'Identique à IS NULL', 0),
(397, 100, 'Uniquement la complétude relationnelle', 0),(398, 100, 'Le support de l\'objet dans les bases de données', 1),(399, 100, 'La suppression des jointures', 0),(400, 100, 'L\'intégration du modèle EA directement en SQL', 0);

-- ============================================================
-- Table : access
-- CORRECTION : réservé aux admins (FK + contrainte de rôle via trigger)
-- admin_user  → FK vers user (role = 'admin' vérifié par trigger)
-- admin_qcm   → représente la catégorie QCM accessible
-- ============================================================
CREATE TABLE `access` (
  `id_access`   INT(11) NOT NULL AUTO_INCREMENT,
  `admin_user`  INT(11) NOT NULL COMMENT 'FK vers user.id_user (doit être admin)',
  `admin_qcm`   INT(11) NOT NULL COMMENT 'FK vers categories.id_categorie',
  `created_at`  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_access`),
  UNIQUE KEY `uk_access` (`admin_user`, `admin_qcm`),
  KEY `fk_access_user` (`admin_user`),
  KEY `fk_access_categorie` (`admin_qcm`),
  CONSTRAINT `fk_access_user`
    FOREIGN KEY (`admin_user`) REFERENCES `user` (`id_user`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_access_categorie`
    FOREIGN KEY (`admin_qcm`) REFERENCES `categories` (`id_categorie`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Trigger : empêche d'accorder un accès à un non-admin
DELIMITER $$
CREATE TRIGGER `trg_access_admin_only_insert`
BEFORE INSERT ON `access`
FOR EACH ROW
BEGIN
  DECLARE v_role VARCHAR(20);
  SELECT `role` INTO v_role FROM `user` WHERE `id_user` = NEW.admin_user;
  IF v_role <> 'admin' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Seuls les utilisateurs avec le rôle admin peuvent avoir des entrées dans access.';
  END IF;
END$$

CREATE TRIGGER `trg_access_admin_only_update`
BEFORE UPDATE ON `access`
FOR EACH ROW
BEGIN
  DECLARE v_role VARCHAR(20);
  SELECT `role` INTO v_role FROM `user` WHERE `id_user` = NEW.admin_user;
  IF v_role <> 'admin' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Seuls les utilisateurs avec le rôle admin peuvent avoir des entrées dans access.';
  END IF;
END$$
DELIMITER ;

-- ============================================================
-- Table : tentatives
-- CORRECTION : FK vers user, DATETIME au lieu de DATE,
--              score TINYINT UNSIGNED (0-100), nb_questions ajouté
-- ============================================================
CREATE TABLE `tentatives` (
  `id_tentative`   INT(11)          NOT NULL AUTO_INCREMENT,
  `id_user`        INT(11)          NOT NULL,
  `date_tentative` DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `score`          TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Score en pourcentage (0-100)',
  `nb_questions`   TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Nombre de questions posées',
  `nb_correctes`   TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Nombre de bonnes réponses',
  `id_categorie`   INT(11)          DEFAULT NULL COMMENT 'Catégorie filtrée (NULL = toutes)',
  PRIMARY KEY (`id_tentative`),
  KEY `fk_tentatives_user` (`id_user`),
  KEY `fk_tentatives_categorie` (`id_categorie`),
  CONSTRAINT `fk_tentatives_user`
    FOREIGN KEY (`id_user`) REFERENCES `user` (`id_user`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_tentatives_categorie`
    FOREIGN KEY (`id_categorie`) REFERENCES `categories` (`id_categorie`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Table : historique_reponses  (NOUVELLE TABLE)
-- Enregistre la réponse donnée pour chaque question de chaque tentative
-- ============================================================
CREATE TABLE `historique_reponses` (
  `id_historique`   INT(11)     NOT NULL AUTO_INCREMENT,
  `id_tentative`    INT(11)     NOT NULL,
  `id_question`     INT(11)     NOT NULL,
  `id_reponse_choisie` INT(11)  NOT NULL COMMENT 'Réponse sélectionnée par l\'étudiant',
  `est_correcte`    TINYINT(1)  NOT NULL DEFAULT 0 COMMENT 'Snapshot au moment de la réponse',
  `temps_reponse_s` SMALLINT UNSIGNED DEFAULT NULL COMMENT 'Temps de réponse en secondes',
  PRIMARY KEY (`id_historique`),
  UNIQUE KEY `uk_tentative_question` (`id_tentative`, `id_question`),
  KEY `fk_hist_tentative` (`id_tentative`),
  KEY `fk_hist_question` (`id_question`),
  KEY `fk_hist_reponse` (`id_reponse_choisie`),
  CONSTRAINT `fk_hist_tentative`
    FOREIGN KEY (`id_tentative`) REFERENCES `tentatives` (`id_tentative`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_hist_question`
    FOREIGN KEY (`id_question`) REFERENCES `questions` (`id_question`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_hist_reponse`
    FOREIGN KEY (`id_reponse_choisie`) REFERENCES `reponses` (`id_reponse`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Vue : v_qcm_correction  (inchangée, juste charset corrigé)
-- ============================================================
CREATE OR REPLACE VIEW `v_qcm_correction` AS
  SELECT
    q.`id_question`,
    c.`nom`        AS `categorie`,
    q.`enonce`,
    q.`difficulte`,
    r.`texte`      AS `bonne_reponse`
  FROM `questions`   q
  JOIN `categories`  c ON q.`id_categorie` = c.`id_categorie`
  JOIN `reponses`    r ON r.`id_question`  = q.`id_question`
  WHERE r.`est_correcte` = 1
  ORDER BY q.`id_question` ASC;

-- ============================================================
-- Vue : v_stats_utilisateur  (NOUVELLE VUE — résumé par étudiant)
-- ============================================================
CREATE OR REPLACE VIEW `v_stats_utilisateur` AS
  SELECT
    u.`id_user`,
    u.`nom`,
    u.`prenom`,
    u.`mail`,
    COUNT(t.`id_tentative`)  AS `nb_tentatives`,
    ROUND(AVG(t.`score`), 1) AS `score_moyen`,
    MAX(t.`score`)           AS `meilleur_score`,
    MAX(t.`date_tentative`)  AS `derniere_tentative`
  FROM `user` u
  LEFT JOIN `tentatives` t ON t.`id_user` = u.`id_user`
  WHERE u.`role` = 'etudiant'
  GROUP BY u.`id_user`, u.`nom`, u.`prenom`, u.`mail`;

-- ============================================================
-- Vue : v_historique_detail  (NOUVELLE VUE — détail par tentative)
-- ============================================================
CREATE OR REPLACE VIEW `v_historique_detail` AS
  SELECT
    t.`id_tentative`,
    t.`date_tentative`,
    t.`score`,
    u.`nom`         AS `nom_etudiant`,
    u.`prenom`      AS `prenom_etudiant`,
    cat.`nom`       AS `categorie`,
    q.`enonce`,
    q.`difficulte`,
    r_choisie.`texte`      AS `reponse_donnee`,
    r_correcte.`texte`     AS `bonne_reponse`,
    h.`est_correcte`,
    h.`temps_reponse_s`
  FROM `historique_reponses` h
  JOIN `tentatives`  t          ON h.`id_tentative`       = t.`id_tentative`
  JOIN `user`        u          ON t.`id_user`             = u.`id_user`
  JOIN `questions`   q          ON h.`id_question`         = q.`id_question`
  JOIN `categories`  cat        ON q.`id_categorie`        = cat.`id_categorie`
  JOIN `reponses`    r_choisie  ON h.`id_reponse_choisie`  = r_choisie.`id_reponse`
  JOIN `reponses`    r_correcte ON r_correcte.`id_question`= q.`id_question`
                               AND r_correcte.`est_correcte` = 1
  ORDER BY t.`date_tentative` DESC, h.`id_question` ASC;

COMMIT;
