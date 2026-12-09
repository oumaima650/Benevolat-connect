-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: benevolat_db
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `benevolat_db`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `benevolat_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `benevolat_db`;

--
-- Table structure for table `administrateur`
--

DROP TABLE IF EXISTS `administrateur`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `administrateur` (
  `id_administrateur` bigint(20) NOT NULL,
  PRIMARY KEY (`id_administrateur`),
  CONSTRAINT `FKf2waa778pknwydqaxsea24cmi` FOREIGN KEY (`id_administrateur`) REFERENCES `utilisateur` (`id_utilisateur`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `administrateur`
--

LOCK TABLES `administrateur` WRITE;
/*!40000 ALTER TABLE `administrateur` DISABLE KEYS */;
INSERT INTO `administrateur` VALUES (9);
/*!40000 ALTER TABLE `administrateur` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `association`
--

DROP TABLE IF EXISTS `association`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `association` (
  `contact` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `latitude` double DEFAULT NULL,
  `longitude` double DEFAULT NULL,
  `nom` varchar(150) NOT NULL,
  `statut_validation` enum('EN_ATTENTE','REFUSE','VALIDE') NOT NULL,
  `ville` varchar(100) DEFAULT NULL,
  `id_association` bigint(20) NOT NULL,
  `id_administrateur` bigint(20) DEFAULT NULL,
  `motif_refus` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`id_association`),
  KEY `FK6h8fkfr9bimolcxt31n3hv5fi` (`id_administrateur`),
  CONSTRAINT `FK5319qgx5avqajlb215ke8mwxx` FOREIGN KEY (`id_association`) REFERENCES `utilisateur` (`id_utilisateur`),
  CONSTRAINT `FK6h8fkfr9bimolcxt31n3hv5fi` FOREIGN KEY (`id_administrateur`) REFERENCES `administrateur` (`id_administrateur`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `association`
--

LOCK TABLES `association` WRITE;
/*!40000 ALTER TABLE `association` DISABLE KEYS */;
INSERT INTO `association` VALUES ('+212 5 22 00 11 22','Collecte et redistribue des denrées alimentaires aux familles en situation de précarité.',NULL,NULL,'Banque Alimentaire Maroc','VALIDE','Casablanca',1,NULL,NULL),('+212 5 37 10 20 30','Lutte contre le décrochage scolaire grâce à l\'accompagnement personnalisé.',NULL,NULL,'Association Al Amal','VALIDE','Rabat',2,NULL,NULL),('+212 5 39 40 50 60','Protège le littoral du détroit par des actions de nettoyage et de sensibilisation.',NULL,NULL,'Tanger Écologie','VALIDE','Tanger',3,NULL,NULL),('+212 5 24 11 22 33','Rompt l\'isolement des personnes âgées en créant des moments de partage.',NULL,NULL,'Lien Générations','VALIDE','Marrakech',4,NULL,NULL),('0696837545','assoication ibtissama ',35.56184464864424,-5.364700282282727,'Ibtissama','VALIDE','Tétouan',6,NULL,NULL),('	06 61 24 87 35','Fondée en 2019, Les Mains Vertes de Tétouan mobilise les habitants autour de la protection de l\'environnement local. Nous organisons des nettoyages de plages (Martil, Cabo Negro), des plantations d\'arbres dans les quartiers et des ateliers de sensibilisation au tri des déchets dans les écoles primaires. Notre objectif : une ville plus propre et des jeunes acteurs de leur environnement. Rejoignez-nous, chaque geste compte !',35.57455262995269,-5.351207646658781,'	Les Mains Vertes de Tétouan','EN_ATTENTE','Tétouan',11,NULL,NULL);
/*!40000 ALTER TABLE `association` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `association_domaine`
--

DROP TABLE IF EXISTS `association_domaine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `association_domaine` (
  `id_association` bigint(20) NOT NULL,
  `id_domaine` bigint(20) NOT NULL,
  KEY `FKp0r1q8tfedipltmmlbgftgd7f` (`id_domaine`),
  KEY `FKkk68qcwbsjnqcldyxvnolwmmn` (`id_association`),
  CONSTRAINT `FKkk68qcwbsjnqcldyxvnolwmmn` FOREIGN KEY (`id_association`) REFERENCES `association` (`id_association`),
  CONSTRAINT `FKp0r1q8tfedipltmmlbgftgd7f` FOREIGN KEY (`id_domaine`) REFERENCES `domaine` (`id_domaine`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `association_domaine`
--

LOCK TABLES `association_domaine` WRITE;
/*!40000 ALTER TABLE `association_domaine` DISABLE KEYS */;
INSERT INTO `association_domaine` VALUES (1,3),(2,10),(3,1),(4,5),(11,4),(11,5),(11,6),(11,8),(11,9),(6,1),(6,2);
/*!40000 ALTER TABLE `association_domaine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `avis`
--

DROP TABLE IF EXISTS `avis`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `avis` (
  `id_avis` bigint(20) NOT NULL AUTO_INCREMENT,
  `id_inscription` bigint(20) NOT NULL,
  `auteur` enum('BENEVOLE','ASSOCIATION') NOT NULL,
  `note` int(11) NOT NULL,
  `commentaire` varchar(1000) DEFAULT NULL,
  `date_avis` datetime(6) NOT NULL,
  PRIMARY KEY (`id_avis`),
  UNIQUE KEY `uq_avis_inscription_auteur` (`id_inscription`,`auteur`),
  CONSTRAINT `fk_avis_inscription` FOREIGN KEY (`id_inscription`) REFERENCES `inscription` (`id_inscription`),
  CONSTRAINT `ck_avis_note` CHECK (`note` between 1 and 5)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `avis`
--

LOCK TABLES `avis` WRITE;
/*!40000 ALTER TABLE `avis` DISABLE KEYS */;
INSERT INTO `avis` VALUES (1,5,'BENEVOLE',5,'mission incroyable et membres gentilles','2026-11-30 22:08:05.000000'),(2,9,'BENEVOLE',4,'c\'etait magnifique','2026-12-01 11:08:06.000000');
/*!40000 ALTER TABLE `avis` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `badge`
--

DROP TABLE IF EXISTS `badge`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `badge` (
  `id_badge` bigint(20) NOT NULL AUTO_INCREMENT,
  `code` varchar(50) NOT NULL,
  `nom` varchar(100) NOT NULL,
  `description` varchar(255) NOT NULL,
  `type` enum('PALIER','SPECIAL') NOT NULL,
  `critere` enum('NIVEAU','RENFORT','MEME_ASSOCIATION','DOMAINES_DIFFERENTS','MEME_DOMAINE','MOIS_CONSECUTIFS') NOT NULL,
  `valeur_critere` int(11) NOT NULL,
  `theme` varchar(30) DEFAULT NULL,
  `ordre` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_badge`),
  UNIQUE KEY `UKsu63qfw5xrdxs2c5h3cx5wp8w` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `badge`
--

LOCK TABLES `badge` WRITE;
/*!40000 ALTER TABLE `badge` DISABLE KEYS */;
INSERT INTO `badge` VALUES (1,'ETINCELLE','Étincelle','Atteindre le niveau 5 : tes premières missions ont allumé l\'étincelle.','PALIER','NIVEAU',5,'etincelle',1),(2,'FLAMME','Flamme','Atteindre le niveau 10 : ton engagement brûle d\'une belle flamme.','PALIER','NIVEAU',10,'flamme',2),(3,'PHARE','Phare','Atteindre le niveau 15 : tu guides et inspires les autres bénévoles.','PALIER','NIVEAU',15,'phare',3),(4,'ETOILE','Étoile','Atteindre le niveau 20 : une étoile de la solidarité.','PALIER','NIVEAU',20,'etoile',4),(5,'CONSTELLATION','Constellation','Atteindre le niveau 25 : ton impact relie toute une communauté.','PALIER','NIVEAU',25,'constellation',5),(6,'LEGENDE','Légende','Atteindre le niveau 30 : une légende du bénévolat.','PALIER','NIVEAU',30,'legende',6),(7,'RENFORT_DE_CHOC','Renfort de choc','Répondre présent à un renfort urgent.','SPECIAL','RENFORT',1,NULL,7),(8,'FIDELE','Fidèle','Réaliser 3 missions avec la même association.','SPECIAL','MEME_ASSOCIATION',3,NULL,8),(9,'EXPLORATEUR','Explorateur','Réaliser des missions dans 3 domaines différents.','SPECIAL','DOMAINES_DIFFERENTS',3,NULL,9),(10,'SPECIALISTE','Spécialiste','Réaliser 5 missions dans un même domaine.','SPECIAL','MEME_DOMAINE',5,NULL,10),(11,'REGULIER','Régulier','Réaliser au moins une mission par mois pendant 3 mois d\'affilée.','SPECIAL','MOIS_CONSECUTIFS',3,NULL,11);
/*!40000 ALTER TABLE `badge` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `benevole`
--

DROP TABLE IF EXISTS `benevole`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `benevole` (
  `biographie` text DEFAULT NULL,
  `date_naissance` date DEFAULT NULL,
  `latitude` double DEFAULT NULL,
  `longitude` double DEFAULT NULL,
  `nom` varchar(100) DEFAULT NULL,
  `prenom` varchar(100) DEFAULT NULL,
  `rayon_deplacement_km` double DEFAULT NULL,
  `telephone` varchar(20) DEFAULT NULL,
  `ville` varchar(100) DEFAULT NULL,
  `id_benevole` bigint(20) NOT NULL,
  PRIMARY KEY (`id_benevole`),
  CONSTRAINT `FKik36q8rcbm70d40sgytqcva0x` FOREIGN KEY (`id_benevole`) REFERENCES `utilisateur` (`id_utilisateur`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `benevole`
--

LOCK TABLES `benevole` WRITE;
/*!40000 ALTER TABLE `benevole` DISABLE KEYS */;
INSERT INTO `benevole` VALUES ('Passionnée de solidarité et d\'environnement. Je cherche à m\'impliquer dans ma région.','2004-10-07',NULL,NULL,'Mohito','Raihana',100,'0659874150','Tétouan',5),('Passionnée de solidarité et d\'environnement. Je cherche à m\'impliquer dans ma région.','2008-12-12',35.574635792847246,-5.351311162825842,'Mohito','Raihana',20,'0659874123','Tétouan',7),('','2004-07-10',35.574790149948996,-5.351484,'Mohito','Raihana',400,'0659874123','Tétouan',8),('Étudiante en informatique, engagée pour l\'écologie et l\'éducation.',NULL,33.5731,-7.5898,'El Idrissi','Yasmine',25,'+212 6 61 22 33 44','Casablanca',10),('Future ingénieure informatique motivée','2004-10-26',35.57456081383069,-5.351248480156703,'Ameziane','Oumaima',350,'0632147895','Tétouan',12),('Étudiante en informatique, engagée pour l\'écologie et l\'éducation.',NULL,33.5731,-7.5898,'El Idrissi','Yasmine',25,'+212 6 61 22 33 44','Casablanca',13);
/*!40000 ALTER TABLE `benevole` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `benevole_competence`
--

DROP TABLE IF EXISTS `benevole_competence`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `benevole_competence` (
  `id_benevole` bigint(20) NOT NULL,
  `id_competence` bigint(20) NOT NULL,
  KEY `FKrk771prknu9lsotv0mn5k6s9t` (`id_competence`),
  KEY `FKkgm49la1wdn873klr0u6mfw5q` (`id_benevole`),
  CONSTRAINT `FKkgm49la1wdn873klr0u6mfw5q` FOREIGN KEY (`id_benevole`) REFERENCES `benevole` (`id_benevole`),
  CONSTRAINT `FKrk771prknu9lsotv0mn5k6s9t` FOREIGN KEY (`id_competence`) REFERENCES `competence` (`id_competence`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `benevole_competence`
--

LOCK TABLES `benevole_competence` WRITE;
/*!40000 ALTER TABLE `benevole_competence` DISABLE KEYS */;
INSERT INTO `benevole_competence` VALUES (5,1),(5,2),(5,8),(5,10),(5,9),(8,1),(8,3),(8,5),(8,2),(8,4),(8,6),(7,1),(7,2),(7,8),(7,10),(12,1),(12,3),(12,5),(12,11),(12,2),(12,6),(12,8),(12,10),(10,12),(10,13),(10,14);
/*!40000 ALTER TABLE `benevole_competence` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `benevole_domaine`
--

DROP TABLE IF EXISTS `benevole_domaine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `benevole_domaine` (
  `id_benevole` bigint(20) NOT NULL,
  `id_domaine` bigint(20) NOT NULL,
  KEY `FKgdpf11tpgb5t6fgwckoip9vc1` (`id_domaine`),
  KEY `FKopgywo0l6pa5ttf76chrwobpr` (`id_benevole`),
  CONSTRAINT `FKgdpf11tpgb5t6fgwckoip9vc1` FOREIGN KEY (`id_domaine`) REFERENCES `domaine` (`id_domaine`),
  CONSTRAINT `FKopgywo0l6pa5ttf76chrwobpr` FOREIGN KEY (`id_benevole`) REFERENCES `benevole` (`id_benevole`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `benevole_domaine`
--

LOCK TABLES `benevole_domaine` WRITE;
/*!40000 ALTER TABLE `benevole_domaine` DISABLE KEYS */;
INSERT INTO `benevole_domaine` VALUES (5,1),(5,2),(5,4),(8,1),(8,2),(8,3),(8,4),(8,5),(8,6),(8,7),(7,3),(7,4),(7,5),(7,6),(12,1),(12,2),(12,4),(12,5),(12,6),(12,7),(12,9),(10,1),(10,10),(13,1),(13,10);
/*!40000 ALTER TABLE `benevole_domaine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `certificat`
--

DROP TABLE IF EXISTS `certificat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `certificat` (
  `id_certificat` bigint(20) NOT NULL AUTO_INCREMENT,
  `code_verification` varchar(64) NOT NULL,
  `date_delivrance` datetime(6) NOT NULL,
  `url_pdf` varchar(500) DEFAULT NULL,
  `id_inscription` bigint(20) NOT NULL,
  PRIMARY KEY (`id_certificat`),
  UNIQUE KEY `UKbmo0re7i13pl8k53j4mflwlnd` (`code_verification`),
  UNIQUE KEY `UKnf1inddiq6haerl7x5fvlau9v` (`id_inscription`),
  CONSTRAINT `FKamdaf2pyqi28qlu5nx7ma4908` FOREIGN KEY (`id_inscription`) REFERENCES `inscription` (`id_inscription`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `certificat`
--

LOCK TABLES `certificat` WRITE;
/*!40000 ALTER TABLE `certificat` DISABLE KEYS */;
INSERT INTO `certificat` VALUES (1,'CMI-2026-281950','2026-10-18 00:43:10.000000',NULL,1),(2,'CMI-2026-328525','2026-10-18 00:43:13.000000',NULL,2),(3,'CMI-2026-708820','2026-10-18 13:48:46.000000',NULL,3),(4,'CMI-2026-094715','2026-10-18 13:48:57.000000',NULL,4),(5,'CMI-2026-701779','2026-10-18 16:18:53.000000','https://res.cloudinary.com/dam3isgtd/raw/upload/v1792340343/certificats/CMI-2026-701779.pdf',5),(6,'CMI-2026-738371','2026-10-26 20:43:52.000000','https://res.cloudinary.com/dam3isgtd/raw/upload/v1793047436/certificats/CMI-2026-738371.pdf',6),(7,'CMI-2026-580515','2026-12-01 10:55:23.000000','https://res.cloudinary.com/dam3isgtd/raw/upload/v1796122533/certificats/CMI-2026-580515.pdf',9);
/*!40000 ALTER TABLE `certificat` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `competence`
--

DROP TABLE IF EXISTS `competence`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `competence` (
  `id_competence` bigint(20) NOT NULL AUTO_INCREMENT,
  `categorie` varchar(100) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `nom` varchar(100) NOT NULL,
  PRIMARY KEY (`id_competence`),
  UNIQUE KEY `UKrrc0ai8b7oycwupef8h16m790` (`nom`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `competence`
--

LOCK TABLES `competence` WRITE;
/*!40000 ALTER TABLE `competence` DISABLE KEYS */;
INSERT INTO `competence` VALUES (1,'Technique','Développement web, maintenance PC, réseaux sociaux','Informatique & Web'),(2,'Éducation','Aide aux devoirs, cours de soutien, alphabétisation','Soutien scolaire'),(3,'Santé','Attestation de formation aux premiers secours','Premiers secours (PSC1)'),(4,'Opérationnel','Conduite (Permis B/C), gestion de stocks, livraison','Logistique & Transport'),(5,'Social','Animation d\'ateliers, organisation de jeux, gestion d\'événements','Animation & Événementiel'),(6,'Créatif','Rédaction d\'articles, création de visuels, réseaux sociaux','Communication & Graphisme'),(7,'Administratif','Tenue de comptes, gestion budgétaire, secrétariat','Comptabilité & Gestion'),(8,'Manuel','Préparation de repas collectifs, service en maraude','Cuisine & Restauration'),(9,'Manuel','Réparations, aménagement d\'espaces verts, éco-construction','Bricolage & Jardinage'),(10,'Social','Accompagnement psychologique, soutien aux personnes isolées','Écoute & Soutien moral'),(11,'Éducation','Traduction de documents, interprétariat','Traduction & Langues'),(12,NULL,NULL,'Cuisine'),(13,NULL,NULL,'Animation'),(14,NULL,NULL,'Logistique');
/*!40000 ALTER TABLE `competence` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `domaine`
--

DROP TABLE IF EXISTS `domaine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `domaine` (
  `id_domaine` bigint(20) NOT NULL AUTO_INCREMENT,
  `categorie` varchar(100) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `nom` varchar(100) NOT NULL,
  PRIMARY KEY (`id_domaine`),
  UNIQUE KEY `UKkyq5l3p6o0bunovesagokpcjc` (`nom`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `domaine`
--

LOCK TABLES `domaine` WRITE;
/*!40000 ALTER TABLE `domaine` DISABLE KEYS */;
INSERT INTO `domaine` VALUES (1,'Environnement','Protection de la nature, recyclage, nettoyages citoyens','Écologie & Environnement'),(2,'Environnement','Refuges pour animaux, sauvetage, soin animalier','Protection Animale'),(3,'Social','Maraudes, distributions alimentaires, vestiaires solidaires','Lutte contre la Pauvreté'),(4,'Éducation','Activités ludiques, sorties culturelles, parrainage','Enfance & Jeunesse'),(5,'Social','Visites de convivialité, lutte contre l\'isolement des séniors','Aide aux Personnes Âgées'),(6,'Santé','Accompagnement du handicap, soutien aux malades et familles','Santé & Handicap'),(7,'Culture','Accessibilité culturelle, soutien aux festivals et musées','Culture & Art'),(8,'Sport','Promotion du sport inclusif et animations sportives','Sport & Handisport'),(9,'Social','Lutte contre les discriminations, aide aux réfugiés','Droits Humains & Égalité'),(10,'Éducation','Accès au savoir, lutte contre l\'illectronisme','Éducation pour tous'),(11,'Humanitaire','Aide d\'urgence, gestion de crises et catastrophes naturelles','Urgence & Catastrophes'),(12,'Social','Accompagnement à l\'emploi, formation et réinsertion','Insertion Professionnelle');
/*!40000 ALTER TABLE `domaine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `image_evenement`
--

DROP TABLE IF EXISTS `image_evenement`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `image_evenement` (
  `id_image` bigint(20) NOT NULL AUTO_INCREMENT,
  `date_publication` datetime(6) NOT NULL,
  `description` text DEFAULT NULL,
  `titre` varchar(150) DEFAULT NULL,
  `url` varchar(500) NOT NULL,
  `id_mission` bigint(20) NOT NULL,
  PRIMARY KEY (`id_image`),
  KEY `FKj5lncflnhxpg5aqjn4lnbato1` (`id_mission`),
  CONSTRAINT `FKj5lncflnhxpg5aqjn4lnbato1` FOREIGN KEY (`id_mission`) REFERENCES `mission` (`id_mission`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `image_evenement`
--

LOCK TABLES `image_evenement` WRITE;
/*!40000 ALTER TABLE `image_evenement` DISABLE KEYS */;
INSERT INTO `image_evenement` VALUES (1,'2026-10-10 23:57:02.000000','Distribution de repas aux nécessiteux','Repas solidaire','/assets/hero-benevoles.jpg',1),(2,'2026-10-10 23:57:02.000000','Accompagnement éducatif','Soutien scolaire','/assets/associations.jpg',2),(3,'2026-10-10 23:57:02.000000','Collecte de déchets sur le littoral','Nettoyage plage','/assets/hero-benevoles.jpg',3),(4,'2026-10-10 23:57:02.000000','Moments de partage avec les résidents','Visites de convivialité','/assets/associations.jpg',4),(5,'2026-10-18 00:42:31.000000','','','https://res.cloudinary.com/dam3isgtd/image/upload/v1792284148/uyzt4e8fd6awku4dujw6.png',5),(6,'2026-10-18 00:42:43.000000','','','https://res.cloudinary.com/dam3isgtd/image/upload/v1792284158/jnu9f4a3esi9cofm4hiq.jpg',5),(7,'2026-10-18 13:48:24.000000','','','https://res.cloudinary.com/dam3isgtd/image/upload/v1792331289/as10ogdvk4ykzfvndptf.jpg',7),(8,'2026-10-18 16:18:37.000000','','','https://res.cloudinary.com/dam3isgtd/image/upload/v1792340316/fnaibwdgj9juhd81pwtr.jpg',8),(9,'2026-10-18 16:18:44.000000','','','https://res.cloudinary.com/dam3isgtd/image/upload/v1792340324/tqiul1c5vyhoryv1wujo.png',8),(10,'2026-11-02 18:28:00.000000','Collecte d\'urgence','Collecte alimentaire','/assets/hero-benevoles.jpg',9),(11,'2026-11-02 18:28:00.000000','Nettoyage d\'urgence','Renfort littoral','/assets/hero-benevoles.jpg',10),(12,'2026-11-02 18:28:00.000000','Formation en ligne','Atelier distant','/assets/associations.jpg',11);
/*!40000 ALTER TABLE `image_evenement` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `image_participation`
--

DROP TABLE IF EXISTS `image_participation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `image_participation` (
  `id_image` bigint(20) NOT NULL AUTO_INCREMENT,
  `date_publication` datetime(6) NOT NULL,
  `description` text DEFAULT NULL,
  `url` varchar(500) NOT NULL,
  `id_inscription` bigint(20) NOT NULL,
  PRIMARY KEY (`id_image`),
  KEY `FKjwy6ah8nbs8jvb1l60b0g55hb` (`id_inscription`),
  CONSTRAINT `FKjwy6ah8nbs8jvb1l60b0g55hb` FOREIGN KEY (`id_inscription`) REFERENCES `inscription` (`id_inscription`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `image_participation`
--

LOCK TABLES `image_participation` WRITE;
/*!40000 ALTER TABLE `image_participation` DISABLE KEYS */;
INSERT INTO `image_participation` VALUES (1,'2026-12-01 11:04:07.000000',NULL,'https://res.cloudinary.com/dam3isgtd/image/upload/v1796123044/zpormc4tlu3vqx5rzobd.png',9),(2,'2026-12-01 11:04:39.000000',NULL,'https://res.cloudinary.com/dam3isgtd/image/upload/v1796123078/cakdxvmwkatsafw4d6bb.png',9),(3,'2026-12-01 11:04:55.000000','khdjvhfhkjerh','https://res.cloudinary.com/dam3isgtd/image/upload/v1796123090/of8ts30sbqvs41ipfqox.png',9);
/*!40000 ALTER TABLE `image_participation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inscription`
--

DROP TABLE IF EXISTS `inscription`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inscription` (
  `id_inscription` bigint(20) NOT NULL AUTO_INCREMENT,
  `date_inscription` datetime(6) NOT NULL,
  `rang` int(11) DEFAULT NULL,
  `rappel_envoye` bit(1) NOT NULL,
  `statut` enum('ANNULEE','CONFIRMEE','EN_LISTE_ATTENTE') NOT NULL,
  `id_benevole` bigint(20) NOT NULL,
  `id_mission` bigint(20) NOT NULL,
  `est_renfort` tinyint(1) NOT NULL DEFAULT 0,
  `statut_presence` enum('EN_ATTENTE','CONFIRMEE','DECLINEE','SANS_REPONSE') DEFAULT NULL,
  `jeton_presence` varchar(64) DEFAULT NULL,
  `proposition_expire_le` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id_inscription`),
  UNIQUE KEY `uq_inscription_benevole_mission` (`id_benevole`,`id_mission`),
  UNIQUE KEY `jeton_presence` (`jeton_presence`),
  KEY `FK1lyrvhii9wlghy5gjkoa5l3hg` (`id_mission`),
  CONSTRAINT `FK1lyrvhii9wlghy5gjkoa5l3hg` FOREIGN KEY (`id_mission`) REFERENCES `mission` (`id_mission`),
  CONSTRAINT `FK5q58gmn9thogay1edu3wd6s4c` FOREIGN KEY (`id_benevole`) REFERENCES `benevole` (`id_benevole`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inscription`
--

LOCK TABLES `inscription` WRITE;
/*!40000 ALTER TABLE `inscription` DISABLE KEYS */;
INSERT INTO `inscription` VALUES (1,'2026-10-17 23:44:25.000000',NULL,'\0','CONFIRMEE',5,5,0,NULL,NULL,NULL),(2,'2026-10-17 23:50:12.000000',NULL,'\0','CONFIRMEE',8,5,0,NULL,NULL,NULL),(3,'2026-10-18 13:25:55.000000',NULL,'\0','CONFIRMEE',5,7,0,NULL,NULL,NULL),(4,'2026-10-18 13:26:29.000000',NULL,'\0','CONFIRMEE',7,7,0,NULL,NULL,NULL),(5,'2026-10-18 16:01:17.000000',NULL,'\0','CONFIRMEE',5,8,0,NULL,NULL,NULL),(6,'2026-10-18 16:01:58.000000',NULL,'\0','CONFIRMEE',7,8,0,NULL,NULL,NULL),(7,'2026-10-18 16:03:12.000000',NULL,'\0','CONFIRMEE',8,8,0,NULL,NULL,NULL),(8,'2026-11-02 19:28:03.000000',NULL,'\0','CONFIRMEE',5,10,1,NULL,NULL,NULL),(9,'2026-11-30 22:21:04.000000',NULL,'','CONFIRMEE',5,13,0,'CONFIRMEE','01e67269f2c36e3c68a9b46e208604b2a8aecdc620521ad4981b1a88d5313697',NULL),(10,'2026-12-07 21:47:10.000000',NULL,'\0','CONFIRMEE',5,14,0,NULL,NULL,NULL),(11,'2026-12-07 21:48:03.000000',NULL,'\0','CONFIRMEE',10,14,0,NULL,NULL,NULL),(12,'2026-12-07 22:02:54.000000',NULL,'\0','CONFIRMEE',10,15,0,NULL,NULL,NULL),(13,'2026-12-07 22:06:59.000000',NULL,'\0','CONFIRMEE',8,15,0,NULL,NULL,NULL),(14,'2026-12-07 22:08:44.000000',NULL,'\0','CONFIRMEE',7,15,0,NULL,NULL,NULL),(15,'2026-12-08 09:47:06.000000',NULL,'\0','CONFIRMEE',7,18,0,NULL,NULL,NULL),(16,'2026-12-08 09:48:43.000000',NULL,'\0','CONFIRMEE',8,18,0,NULL,NULL,NULL);
/*!40000 ALTER TABLE `inscription` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mission`
--

DROP TABLE IF EXISTS `mission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mission` (
  `id_mission` bigint(20) NOT NULL AUTO_INCREMENT,
  `adresse` varchar(255) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `date_debut` datetime(6) NOT NULL,
  `date_fin` datetime(6) NOT NULL,
  `description` text DEFAULT NULL,
  `est_signalee` bit(1) NOT NULL,
  `latitude` decimal(9,6) DEFAULT NULL,
  `longitude` decimal(9,6) DEFAULT NULL,
  `nb_places` int(11) NOT NULL,
  `nb_places_liste_attente` int(11) NOT NULL,
  `nb_renfort_demande` int(11) NOT NULL,
  `statut` enum('ANNULEE','BROUILLON','CLOTUREE','SATUREE','EN_COURS','PUBLIEE','RENFORT_URGENT','TERMINEE') NOT NULL,
  `titre` varchar(150) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `id_association` bigint(20) NOT NULL,
  `id_domaine` bigint(20) NOT NULL,
  `motif_signalement` varchar(500) DEFAULT NULL,
  `est_masquee` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_mission`),
  KEY `FK6w4nunoqi11m0n2f02sxruq24` (`id_association`),
  KEY `FK489aowdf8dsxpf96pithn9u5h` (`id_domaine`),
  CONSTRAINT `FK489aowdf8dsxpf96pithn9u5h` FOREIGN KEY (`id_domaine`) REFERENCES `domaine` (`id_domaine`),
  CONSTRAINT `FK6w4nunoqi11m0n2f02sxruq24` FOREIGN KEY (`id_association`) REFERENCES `association` (`id_association`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mission`
--

LOCK TABLES `mission` WRITE;
/*!40000 ALTER TABLE `mission` DISABLE KEYS */;
INSERT INTO `mission` VALUES (1,'Bd Mohammed V, Derb Omar, Casablanca','2026-10-10 23:57:02.000000','2026-10-12 23:57:02.000000','2026-10-14 23:57:02.000000','Préparation et distribution de repas chauds aux familles du quartier, de 17h à 21h.','\0',33.592800,-7.613400,10,0,0,'TERMINEE','Distribution de repas solidaires','2026-10-10 23:57:02.000000',1,3,NULL,0),(2,'Collège Al Amal, Av. Hassan II, Rabat','2026-10-10 23:57:02.000000','2026-10-15 23:57:02.000000','2026-11-09 23:57:02.000000','Aide aux devoirs en mathématiques et en français pour des élèves de 3e, deux heures par semaine.','\0',34.017000,-6.832000,8,0,0,'TERMINEE','Soutien scolaire au collège Al Amal','2026-10-10 23:57:02.000000',2,10,NULL,0),(3,'Plage des Sablettes, Malabata, Tanger','2026-10-10 23:57:02.000000','2026-10-17 23:57:02.000000','2026-10-18 03:57:02.000000','Collecte et tri des déchets sur la plage. Gants et sacs fournis.','\0',35.776700,-5.783600,20,0,0,'TERMINEE','Nettoyage de la plage des Sablettes','2026-10-10 23:57:02.000000',3,1,NULL,0),(4,'Résidence Al Wafae, Guéliz, Marrakech','2026-10-10 23:57:02.000000','2026-10-20 23:57:02.000000','2026-11-19 23:57:02.000000','Visites de convivialité et petites sorties avec des résidents d\'une maison de retraite.','\0',31.634000,-8.010000,6,0,0,'TERMINEE','Accompagnement des personnes âgées','2026-10-10 23:57:02.000000',4,5,NULL,0),(5,'Metamar, Tétouan','2026-10-12 22:51:46.000000','2026-10-17 21:51:00.000000','2026-10-17 22:58:00.000000','kjhkhkjh','\0',35.571558,-5.367177,2,0,0,'CLOTUREE','Reparation du datashow et wifi dans Ensa','2026-10-18 15:57:27.000000',6,1,NULL,0),(6,'Avenue Thami Ouzzani, Tétouan','2026-10-18 13:16:57.000000','2026-10-18 12:20:00.000000','2026-10-18 12:35:00.000000','raparation','\0',35.575642,-5.353371,2,0,0,'CLOTUREE','Reparation de la salle , du datashow et wifi dans Ensa','2026-10-26 20:49:13.000000',6,1,NULL,0),(7,NULL,'2026-10-18 13:24:04.000000','2026-10-18 13:30:00.000000','2026-10-18 13:45:00.000000','don du sang','\0',35.578500,-5.368400,0,0,1,'TERMINEE','Don du sang','2026-10-18 13:31:45.000000',6,6,NULL,0),(8,'Boulevard Sebta, Tétouan','2026-10-18 16:00:21.000000','2026-10-18 16:05:00.000000','2026-10-18 16:15:00.000000','Don du sang deux jours','\0',35.562454,-5.364500,0,3,0,'TERMINEE','Campaign de don du sang','2026-10-18 16:04:07.000000',6,6,NULL,0),(9,'Marché Central, Casablanca','2026-11-02 18:28:00.000000','2026-11-06 18:28:00.000000','2026-11-06 23:28:00.000000','Collecte de denrées non périssables. Toutes les places sont prises, liste d\'attente ouverte.','\0',33.595000,-7.618000,0,8,0,'TERMINEE','Collecte alimentaire d\'urgence','2026-11-02 18:28:00.000000',1,3,NULL,0),(10,'Plage Malabata, Tanger','2026-11-02 18:28:00.000000','2026-11-02 16:28:00.000000','2026-11-03 18:28:00.000000','Appel à renfort immédiat pour sécuriser le littoral après la tempête.','\0',35.788200,-5.720000,0,1,0,'TERMINEE','Renfort nettoyage après tempête','2026-11-02 19:28:04.000000',3,1,NULL,0),(11,NULL,'2026-11-02 18:28:00.000000','2026-11-14 18:28:00.000000','2026-11-14 21:28:00.000000','Initiation visio aux outils collaboratifs pour les bénévoles des associations partenaires.','\0',NULL,NULL,15,0,0,'TERMINEE','Atelier numérique à distance','2026-11-02 18:36:34.000000',1,10,NULL,1),(12,'Fendlaoua','2026-11-23 21:34:59.000000','2026-11-25 08:00:00.000000','2026-11-25 17:00:00.000000','s\'integrer davantage avec les orphelins , faire des activités , passer une journee d\'integration','\0',35.580331,-5.423589,20,10,0,'TERMINEE','Sortie avec les orphelins','2026-11-23 22:27:46.000000',6,4,NULL,0),(13,'Fendlaoua','2026-11-30 22:16:16.000000','2026-12-01 10:00:00.000000','2026-12-01 17:00:00.000000','s\'integrer davantage avec les orphelins , faire des activités , passer une journee d\'integration','\0',35.580331,-5.423589,2,5,0,'CLOTUREE','Sortie avec les orphelins','2026-12-01 10:55:14.000000',6,4,NULL,0),(14,'Fendlaoua','2026-11-30 22:16:16.000000','2027-01-01 10:00:00.000000','2027-01-01 17:00:00.000000','s\'integrer davantage avec les orphelins , faire des activités , passer une journee d\'integration','\0',35.580331,-5.423589,2,5,2,'RENFORT_URGENT','Sortie avec les orphelins','2026-12-07 21:49:26.000000',6,4,NULL,0),(15,'Fendlaoua','2026-11-30 22:16:16.000000','2027-02-01 10:00:00.000000','2027-02-01 17:00:00.000000','s\'integrer davantage avec les orphelins , faire des activités , passer une journee d\'integration','\0',35.580331,-5.423589,1,5,2,'RENFORT_URGENT','Sortie avec les orphelins','2026-12-07 22:14:18.000000',6,4,NULL,0),(16,'Fendlaoua','2026-11-30 22:16:16.000000','2027-03-01 11:00:00.000000','2027-03-01 18:00:00.000000','s\'integrer davantage avec les orphelins , faire des activités , passer une journee d\'integration','\0',35.580331,-5.423589,3,5,0,'PUBLIEE','Sortie avec les orphelins','2026-12-07 22:43:14.000000',6,4,NULL,0),(17,'Rue Abou Bakr Razi, Tétouan','2026-12-07 21:42:56.000000','2026-12-09 09:30:00.000000','2026-10-09 21:30:00.000000','Nous avons besoin de bénévoles pour nous aider à collecter, trier et empaqueter des fournitures scolaires (cahiers, stylos, cartables) pour des enfants issus de familles défavorisées.\n\nTâches : Accueil des donateurs, tri des articles par catégorie, vérification de l\'état du matériel, mise en carton et préparation des kits.\n\nAmbiance : Convivialité, esprit d\'équipe et musique d\'ambiance !','\0',35.572692,-5.355311,3,3,0,'PUBLIEE','Collecte et tri de fournitures scolaires pour la rentrée','2026-12-07 21:42:56.000000',6,3,NULL,0),(18,'Plaza Primo de Rivera, Tétouan','2026-12-07 22:42:54.000000','2026-12-10 13:30:00.000000','2026-12-10 19:00:00.000000','Aide à la préparation des repas, service et distribution aux personnes dans le besoin.','\0',35.570134,-5.374284,0,1,0,'SATUREE','Distribution de repas chauds aux sans-abris','2026-12-08 09:51:21.000000',6,3,NULL,0),(19,'Plaza Primo de Rivera, Tétouan','2026-12-07 22:42:54.000000','2026-12-17 13:30:00.000000','2026-12-17 19:00:00.000000','Aide à la préparation des repas, service et distribution aux personnes dans le besoin.','\0',35.570134,-5.374284,2,2,0,'PUBLIEE','Distribution de repas chauds aux sans-abris','2026-12-07 22:42:54.000000',6,3,NULL,0),(20,'Plaza Primo de Rivera, Tétouan','2026-12-07 22:42:54.000000','2026-12-24 13:30:00.000000','2026-12-24 19:00:00.000000','Aide à la préparation des repas, service et distribution aux personnes dans le besoin.','\0',35.570134,-5.374284,2,2,0,'PUBLIEE','Distribution de repas chauds aux sans-abris','2026-12-07 22:42:54.000000',6,3,NULL,0),(21,'Plaza Primo de Rivera, Tétouan','2026-12-07 22:42:54.000000','2026-12-31 13:30:00.000000','2026-12-31 19:00:00.000000','Aide à la préparation des repas, service et distribution aux personnes dans le besoin.','\0',35.570134,-5.374284,2,2,0,'BROUILLON','Distribution de repas chauds aux sans-abris','2026-12-08 10:05:14.000000',6,3,NULL,0);
/*!40000 ALTER TABLE `mission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mission_competence`
--

DROP TABLE IF EXISTS `mission_competence`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mission_competence` (
  `id_mission` bigint(20) NOT NULL,
  `id_competence` bigint(20) NOT NULL,
  KEY `FK46ll4il95pfeieotycqofdrss` (`id_competence`),
  KEY `FKeyegk1i2t03gsqjpnelcsafwb` (`id_mission`),
  CONSTRAINT `FK46ll4il95pfeieotycqofdrss` FOREIGN KEY (`id_competence`) REFERENCES `competence` (`id_competence`),
  CONSTRAINT `FKeyegk1i2t03gsqjpnelcsafwb` FOREIGN KEY (`id_mission`) REFERENCES `mission` (`id_mission`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mission_competence`
--

LOCK TABLES `mission_competence` WRITE;
/*!40000 ALTER TABLE `mission_competence` DISABLE KEYS */;
INSERT INTO `mission_competence` VALUES (6,1),(6,2),(6,5),(7,3),(7,10),(8,3),(8,10),(9,8),(9,4),(10,9),(11,1),(13,5),(13,6),(17,4),(17,5),(17,6),(18,4),(18,10),(18,11),(18,12),(19,4),(19,10),(19,11),(19,12),(20,4),(20,10),(20,11),(20,12),(21,4),(21,10),(21,11),(21,12);
/*!40000 ALTER TABLE `mission_competence` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notification`
--

DROP TABLE IF EXISTS `notification`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `notification` (
  `id_notification` bigint(20) NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `lue` bit(1) NOT NULL,
  `message` text NOT NULL,
  `statut_envoi` enum('ECHEC','ENVOYE','EN_ATTENTE') NOT NULL,
  `titre` varchar(200) NOT NULL,
  `type` enum('EMAIL','NOTIF_PUSH') NOT NULL,
  `id_utilisateur` bigint(20) NOT NULL,
  `categorie` varchar(30) NOT NULL DEFAULT 'SYSTEME',
  `lien` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_notification`),
  KEY `FKg2ycjdo3tuawcelq7vxlp8pc4` (`id_utilisateur`),
  CONSTRAINT `FKg2ycjdo3tuawcelq7vxlp8pc4` FOREIGN KEY (`id_utilisateur`) REFERENCES `utilisateur` (`id_utilisateur`)
) ENGINE=InnoDB AUTO_INCREMENT=42 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notification`
--

LOCK TABLES `notification` WRITE;
/*!40000 ALTER TABLE `notification` DISABLE KEYS */;
INSERT INTO `notification` VALUES (1,'2026-11-02 18:35:19.000000','','Votre mission « Atelier numérique à distance » a été masquée et n\'est plus visible du public.\nMotif : vhjgjvjhvjvg\nContactez l\'équipe CountMeIn pour plus d\'informations.','ENVOYE','Mission masquée par la modération','NOTIF_PUSH',1,'MODERATION','/association/missions'),(2,'2026-11-02 18:36:25.000000','','Votre mission « Atelier numérique à distance » est de nouveau visible du public.','ENVOYE','Mission rétablie','NOTIF_PUSH',1,'MODERATION','/association/missions'),(3,'2026-11-02 18:36:34.000000','','Votre mission « Atelier numérique à distance » a été masquée et n\'est plus visible du public.\nMotif : uhugkyuggkuj\nContactez l\'équipe CountMeIn pour plus d\'informations.','ENVOYE','Mission masquée par la modération','NOTIF_PUSH',1,'MODERATION','/association/missions'),(4,'2026-11-02 19:28:04.000000','\0','Le besoin de renfort de la mission « Renfort nettoyage après tempête » est entièrement comblé.','ENVOYE','Renfort comblé','NOTIF_PUSH',3,'RENFORT','/association/renforts'),(5,'2026-11-02 19:28:04.000000','','Votre inscription à la mission « Renfort nettoyage après tempête » est confirmée. Merci pour votre engagement !','ENVOYE','Inscription confirmée','NOTIF_PUSH',5,'INSCRIPTION','/missions/10'),(6,'2026-11-02 19:28:04.000000','\0','Raihana Mohito s\'est inscrit(e) à « Renfort nettoyage après tempête ».','EN_ATTENTE','Nouvel inscrit','NOTIF_PUSH',3,'INSCRIPTION','/association/inscrits'),(7,'2026-11-10 09:17:45.000000','\0','La mission « Soutien scolaire au collège Al Amal » est terminée. Merci pour votre engagement !','ENVOYE','Mission terminée : pensez aux certificats','NOTIF_PUSH',2,'CERTIFICAT','/association/certificats'),(8,'2026-11-10 09:17:45.000000','\0','La mission « Collecte alimentaire d\'urgence » est terminée. Merci pour votre engagement !','ENVOYE','Mission terminée : pensez aux certificats','NOTIF_PUSH',1,'CERTIFICAT','/association/certificats'),(9,'2026-11-10 09:17:45.000000','\0','La mission « Renfort nettoyage après tempête » est terminée. Merci pour votre engagement !\nValidez la présence de vos 1 participant(s) et délivrez-leur leur certificat de bénévolat depuis votre espace.','ENVOYE','Mission terminée : pensez aux certificats','NOTIF_PUSH',3,'CERTIFICAT','/association/certificats'),(10,'2026-11-23 21:22:03.000000','\0','La mission « Accompagnement des personnes âgées » est terminée. Merci pour votre engagement !','ENVOYE','Mission terminée : pensez aux certificats','NOTIF_PUSH',4,'CERTIFICAT','/association/certificats'),(11,'2026-11-23 21:22:04.000000','\0','La mission « Atelier numérique à distance » est terminée. Merci pour votre engagement !','ENVOYE','Mission terminée : pensez aux certificats','NOTIF_PUSH',1,'CERTIFICAT','/association/certificats'),(12,'2026-11-23 22:54:43.000000','\0','L\'association « 	Les Mains Vertes de Tétouan » (Tétouan) vient de s\'inscrire et attend votre validation.','ENVOYE','Nouvelle association à valider','NOTIF_PUSH',9,'VALIDATION','/admin/associations'),(13,'2026-11-30 21:55:06.000000','','La mission « Sortie avec les orphelins » est terminée. Merci pour votre engagement !','ENVOYE','Mission terminée : pensez aux certificats','NOTIF_PUSH',6,'CERTIFICAT','/association/certificats'),(14,'2026-11-30 22:08:05.000000','','Raihana a noté la mission « Campaign de don du sang ».','EN_ATTENTE','Nouvel avis : 5/5','NOTIF_PUSH',6,'SYSTEME','/association/inscrits'),(15,'2026-11-30 22:21:04.000000','\0','Votre inscription à la mission « Sortie avec les orphelins » est confirmée. Merci pour votre engagement !','ENVOYE','Inscription confirmée','NOTIF_PUSH',5,'INSCRIPTION','/missions/13'),(16,'2026-11-30 22:21:04.000000','\0','Raihana Mohito s\'est inscrit(e) à « Sortie avec les orphelins ».','EN_ATTENTE','Nouvel inscrit','NOTIF_PUSH',6,'INSCRIPTION','/association/inscrits'),(17,'2026-11-30 22:21:42.000000','\0','La mission « Sortie avec les orphelins » commence mardi 1 décembre 2026 à 11h00. Confirmez votre présence ou signalez que vous ne pouvez plus venir.','EN_ATTENTE','Rappel : votre mission commence bientôt','NOTIF_PUSH',5,'RAPPEL','/presence?jeton=01e67269f2c36e3c68a9b46e208604b2a8aecdc620521ad4981b1a88d5313697'),(18,'2026-11-30 22:22:33.000000','\0','Raihana Mohito a confirmé sa présence à « Sortie avec les orphelins ».','EN_ATTENTE','Présence confirmée','NOTIF_PUSH',6,'INSCRIPTION','/association/inscrits'),(19,'2026-12-01 10:55:14.000000','\0','La mission « Sortie avec les orphelins » est terminée. Merci ! Prenez une minute pour la noter : votre avis aide l\'association à s\'améliorer.','ENVOYE','Comment s\'est passée votre mission ?','NOTIF_PUSH',5,'SYSTEME','/benevole/parcours'),(20,'2026-12-01 10:55:33.000000','\0','Ibtissama vous a délivré un certificat pour la mission « Sortie avec les orphelins ».','EN_ATTENTE','Nouveau certificat de bénévolat','NOTIF_PUSH',5,'CERTIFICAT','/benevole/parcours'),(21,'2026-12-01 10:55:33.000000','\0','Bravo ! Grâce à ta dernière mission, tu passes au niveau 4 « Coéquipier ».','EN_ATTENTE','Niveau 4 atteint : Coéquipier','NOTIF_PUSH',5,'GAMIFICATION','/benevole/badges'),(22,'2026-12-01 10:55:33.000000','\0','Tu as débloqué le badge « Explorateur ». Réaliser des missions dans 3 domaines différents.','ENVOYE','Nouveau badge : Explorateur','NOTIF_PUSH',5,'GAMIFICATION','/benevole/badges'),(23,'2026-12-01 11:02:42.000000','\0','Raihana a noté la mission « Sortie avec les orphelins ».','EN_ATTENTE','Nouvel avis : 5/5','NOTIF_PUSH',6,'SYSTEME','/association/inscrits'),(24,'2026-12-07 20:53:39.000000','\0','Bonne nouvelle : l\'équipe CountMeIn a validé « 	Les Mains Vertes de Tétouan ». Vous pouvez maintenant publier vos missions.','ENVOYE','Votre association est validée !','NOTIF_PUSH',11,'VALIDATION','/association'),(25,'2026-12-07 21:47:10.000000','\0','Votre inscription à la mission « Sortie avec les orphelins » est confirmée. Merci pour votre engagement !','ENVOYE','Inscription confirmée','NOTIF_PUSH',5,'INSCRIPTION','/missions/14'),(26,'2026-12-07 21:47:10.000000','\0','Raihana Mohito s\'est inscrit(e) à « Sortie avec les orphelins ».','EN_ATTENTE','Nouvel inscrit','NOTIF_PUSH',6,'INSCRIPTION','/association/inscrits'),(27,'2026-12-07 21:48:03.000000','\0','Votre inscription à la mission « Sortie avec les orphelins » est confirmée. Merci pour votre engagement !','ENVOYE','Inscription confirmée','NOTIF_PUSH',10,'INSCRIPTION','/missions/14'),(28,'2026-12-07 21:48:03.000000','\0','Yasmine El Idrissi s\'est inscrit(e) à « Sortie avec les orphelins ».','EN_ATTENTE','Nouvel inscrit','NOTIF_PUSH',6,'INSCRIPTION','/association/inscrits'),(29,'2026-12-07 22:02:54.000000','\0','Votre inscription à la mission « Sortie avec les orphelins » est confirmée. Merci pour votre engagement !','ENVOYE','Inscription confirmée','NOTIF_PUSH',10,'INSCRIPTION','/missions/15'),(30,'2026-12-07 22:02:54.000000','\0','Yasmine El Idrissi s\'est inscrit(e) à « Sortie avec les orphelins ».','EN_ATTENTE','Nouvel inscrit','NOTIF_PUSH',6,'INSCRIPTION','/association/inscrits'),(31,'2026-12-07 22:06:59.000000','\0','Votre inscription à la mission « Sortie avec les orphelins » est confirmée. Merci pour votre engagement !','ENVOYE','Inscription confirmée','NOTIF_PUSH',8,'INSCRIPTION','/missions/15'),(32,'2026-12-07 22:06:59.000000','\0','Raihana Mohito s\'est inscrit(e) à « Sortie avec les orphelins ».','EN_ATTENTE','Nouvel inscrit','NOTIF_PUSH',6,'INSCRIPTION','/association/inscrits'),(33,'2026-12-07 22:08:44.000000','\0','La mission « Sortie avec les orphelins » est complète. Vous êtes n°1 sur la liste d\'attente : vous serez prévenu(e) dès qu\'une place se libère.','ENVOYE','Vous êtes en liste d\'attente (rang 1)','NOTIF_PUSH',7,'LISTE_ATTENTE','/missions/15'),(34,'2026-12-07 22:08:44.000000','\0','Raihana Mohito a rejoint la liste d\'attente de « Sortie avec les orphelins ».','EN_ATTENTE','Nouvelle inscription en liste d\'attente','NOTIF_PUSH',6,'INSCRIPTION','/association/inscrits'),(35,'2026-12-07 22:14:18.000000','\0','Bonne nouvelle : vous passez de la liste d\'attente à une place confirmée pour la mission « Sortie avec les orphelins ».','ENVOYE','Une place s\'est libérée : vous êtes confirmé(e) !','NOTIF_PUSH',7,'PROMOTION','/missions/15'),(36,'2026-12-08 09:47:06.000000','\0','Votre inscription à la mission « Distribution de repas chauds aux sans-abris » est confirmée. Merci pour votre engagement !','ENVOYE','Inscription confirmée','NOTIF_PUSH',7,'INSCRIPTION','/missions/18'),(37,'2026-12-08 09:47:06.000000','\0','Raihana Mohito s\'est inscrit(e) à « Distribution de repas chauds aux sans-abris ».','EN_ATTENTE','Nouvel inscrit','NOTIF_PUSH',6,'INSCRIPTION','/association/inscrits'),(38,'2026-12-08 09:48:43.000000','\0','Votre inscription à la mission « Distribution de repas chauds aux sans-abris » est confirmée. Merci pour votre engagement !','ENVOYE','Inscription confirmée','NOTIF_PUSH',8,'INSCRIPTION','/missions/18'),(39,'2026-12-08 09:48:43.000000','\0','Raihana Mohito s\'est inscrit(e) à « Distribution de repas chauds aux sans-abris ».','EN_ATTENTE','Nouvel inscrit','NOTIF_PUSH',6,'INSCRIPTION','/association/inscrits'),(40,'2026-12-08 09:51:21.000000','\0','La mission « Distribution de repas chauds aux sans-abris » est complète. Vous êtes n°1 sur la liste d\'attente : vous serez prévenu(e) dès qu\'une place se libère.','ENVOYE','Vous êtes en liste d\'attente (rang 1)','NOTIF_PUSH',5,'LISTE_ATTENTE','/missions/18'),(41,'2026-12-08 09:51:21.000000','\0','Raihana Mohito a rejoint la liste d\'attente de « Distribution de repas chauds aux sans-abris ».','EN_ATTENTE','Nouvelle inscription en liste d\'attente','NOTIF_PUSH',6,'INSCRIPTION','/association/inscrits');
/*!40000 ALTER TABLE `notification` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `obtention`
--

DROP TABLE IF EXISTS `obtention`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `obtention` (
  `id_obtention` bigint(20) NOT NULL AUTO_INCREMENT,
  `date_attribution` datetime(6) NOT NULL,
  `id_badge` bigint(20) NOT NULL,
  `id_benevole` bigint(20) NOT NULL,
  `vu` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_obtention`),
  UNIQUE KEY `uq_obtention` (`id_benevole`,`id_badge`),
  KEY `FK9gmavd34hdacj07ss2uxcalld` (`id_badge`),
  CONSTRAINT `FK9gmavd34hdacj07ss2uxcalld` FOREIGN KEY (`id_badge`) REFERENCES `badge` (`id_badge`),
  CONSTRAINT `FKhmvurs6496phvpmknd6ldhb2l` FOREIGN KEY (`id_benevole`) REFERENCES `benevole` (`id_benevole`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `obtention`
--

LOCK TABLES `obtention` WRITE;
/*!40000 ALTER TABLE `obtention` DISABLE KEYS */;
INSERT INTO `obtention` VALUES (1,'2026-11-02 18:28:00.000000',8,5,1),(2,'2026-12-01 10:55:33.000000',9,5,1);
/*!40000 ALTER TABLE `obtention` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_reset_token`
--

DROP TABLE IF EXISTS `password_reset_token`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `password_reset_token` (
  `id_token` bigint(20) NOT NULL AUTO_INCREMENT,
  `date_expiration` datetime(6) NOT NULL,
  `token` varchar(255) NOT NULL,
  `id_utilisateur` bigint(20) NOT NULL,
  PRIMARY KEY (`id_token`),
  UNIQUE KEY `UKg0guo4k8krgpwuagos61oc06j` (`token`),
  UNIQUE KEY `UKmtin47vf3pwxlc2e7yls7i3fl` (`id_utilisateur`),
  CONSTRAINT `FKk2laaajfbvy8wd592d5ka99gp` FOREIGN KEY (`id_utilisateur`) REFERENCES `utilisateur` (`id_utilisateur`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_token`
--

LOCK TABLES `password_reset_token` WRITE;
/*!40000 ALTER TABLE `password_reset_token` DISABLE KEYS */;
INSERT INTO `password_reset_token` VALUES (5,'2026-12-08 20:59:46.000000','5ad08827-0892-46f2-bb5a-556138bb8703',5);
/*!40000 ALTER TABLE `password_reset_token` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `score_matching`
--

DROP TABLE IF EXISTS `score_matching`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `score_matching` (
  `id_score` bigint(20) NOT NULL AUTO_INCREMENT,
  `date_calcul` datetime(6) NOT NULL,
  `explication` text DEFAULT NULL,
  `methode` enum('FORMULE','IA') NOT NULL,
  `score` int(11) NOT NULL,
  `id_benevole` bigint(20) NOT NULL,
  `id_mission` bigint(20) NOT NULL,
  PRIMARY KEY (`id_score`),
  UNIQUE KEY `uq_score_benevole_mission` (`id_benevole`,`id_mission`),
  KEY `FKqq8ooletvb0ynv1wlcvcbo9ck` (`id_mission`),
  CONSTRAINT `FK7vonwicwmmrhl7vcpyfsm07q2` FOREIGN KEY (`id_benevole`) REFERENCES `benevole` (`id_benevole`),
  CONSTRAINT `FKqq8ooletvb0ynv1wlcvcbo9ck` FOREIGN KEY (`id_mission`) REFERENCES `mission` (`id_mission`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `score_matching`
--

LOCK TABLES `score_matching` WRITE;
/*!40000 ALTER TABLE `score_matching` DISABLE KEYS */;
INSERT INTO `score_matching` VALUES (1,'2026-11-24 10:26:36.000000','Dans ta ville · Association que tu as déjà aidée','FORMULE',65,5,12),(2,'2026-11-30 22:20:55.000000','Dans ta ville · Association que tu as déjà aidée','FORMULE',50,5,13),(3,'2026-12-07 21:46:38.000000','Dans ta ville · Association que tu as déjà aidée','FORMULE',65,5,14),(4,'2026-12-08 09:52:31.000000','Dans ta ville · Association que tu as déjà aidée','FORMULE',50,5,17),(7,'2026-12-07 21:50:09.000000','À 6,6 km de chez toi · Renfort urgent · Association que tu as déjà aidée','FORMULE',72,7,14),(8,'2026-12-07 21:50:09.000000','À 0,4 km de chez toi · Association que tu as déjà aidée','FORMULE',69,7,17),(9,'2026-12-07 22:02:43.000000','Mission ouverte qui a besoin de bénévoles.','FORMULE',35,10,15),(10,'2026-12-07 22:02:43.000000','Mission ouverte qui a besoin de bénévoles.','FORMULE',20,10,17),(11,'2026-12-07 22:06:22.000000','À 6,6 km de chez toi · Renfort urgent · Association que tu as déjà aidée','FORMULE',84,8,14),(12,'2026-12-07 22:06:22.000000','À 6,6 km de chez toi · Association que tu as déjà aidée','FORMULE',78,8,15),(13,'2026-12-07 22:06:22.000000','À 0,4 km de chez toi · 3/3 compétences requises · Association que tu as déjà aidée','FORMULE',100,8,17),(14,'2026-12-08 09:46:46.000000','À 6,6 km de chez toi · Association que tu as déjà aidée','FORMULE',72,7,16),(15,'2026-12-08 09:46:47.000000','À 2,1 km de chez toi · 1/4 compétences requises · Association que tu as déjà aidée','FORMULE',73,7,18),(16,'2026-12-08 09:46:47.000000','À 2,1 km de chez toi · 1/4 compétences requises · Association que tu as déjà aidée','FORMULE',73,7,19),(17,'2026-12-08 09:46:47.000000','À 2,1 km de chez toi · 1/4 compétences requises · Association que tu as déjà aidée','FORMULE',73,7,20),(18,'2026-12-08 09:46:47.000000','À 2,1 km de chez toi · 1/4 compétences requises · Association que tu as déjà aidée','FORMULE',73,7,21),(19,'2026-12-08 09:48:28.000000','À 6,6 km de chez toi · Association que tu as déjà aidée','FORMULE',84,8,16),(20,'2026-12-08 09:48:28.000000','À 2,1 km de chez toi · 1/4 compétences requises · Association que tu as déjà aidée','FORMULE',67,8,18),(21,'2026-12-08 09:48:28.000000','À 2,1 km de chez toi · 1/4 compétences requises · Association que tu as déjà aidée','FORMULE',77,8,19),(22,'2026-12-08 09:48:28.000000','À 2,1 km de chez toi · 1/4 compétences requises · Association que tu as déjà aidée','FORMULE',77,8,20),(23,'2026-12-08 09:48:28.000000','À 2,1 km de chez toi · 1/4 compétences requises · Association que tu as déjà aidée','FORMULE',77,8,21),(24,'2026-12-08 09:52:31.000000','Dans ta ville · Renfort urgent · Association que tu as déjà aidée','FORMULE',65,5,15),(25,'2026-12-08 09:52:31.000000','Dans ta ville · Association que tu as déjà aidée','FORMULE',65,5,16),(26,'2026-12-08 09:52:31.000000','Dans ta ville · 1/4 compétences requises · Association que tu as déjà aidée','FORMULE',58,5,19),(27,'2026-12-08 09:52:31.000000','Dans ta ville · 1/4 compétences requises · Association que tu as déjà aidée','FORMULE',58,5,20),(28,'2026-12-08 09:52:31.000000','Dans ta ville · 1/4 compétences requises · Association que tu as déjà aidée','FORMULE',58,5,21);
/*!40000 ALTER TABLE `score_matching` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `utilisateur`
--

DROP TABLE IF EXISTS `utilisateur`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `utilisateur` (
  `id_utilisateur` bigint(20) NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `email` varchar(255) NOT NULL,
  `mot_de_passe` varchar(255) NOT NULL,
  `notif_est_active` bit(1) NOT NULL,
  `photo_profil` varchar(500) DEFAULT NULL,
  `statut` enum('ACTIF','DESACTIVE','SUSPENDUE') NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id_utilisateur`),
  UNIQUE KEY `UKrma38wvnqfaf66vvmi57c71lo` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `utilisateur`
--

LOCK TABLES `utilisateur` WRITE;
/*!40000 ALTER TABLE `utilisateur` DISABLE KEYS */;
INSERT INTO `utilisateur` VALUES (1,'2026-10-10 23:57:02.000000','raihana.mohito3@gmail.com','$2a$10$er62ZyhzzzJp239Xufj93ebTCoweiZE8qi.VIxA2HLD9qwq7v0NZa','','/assets/associations.jpg','ACTIF','2026-11-02 18:46:45.000000'),(2,'2026-10-10 23:57:02.000000','al.amal@email.com','$2a$10$jxzE9SYJW6Tljz5CuWfQs.9wnEABo/oYJ63/h/gtp04N8ZM4u5YRa','','/assets/associations.jpg','ACTIF','2026-10-10 23:57:02.000000'),(3,'2026-10-10 23:57:02.000000','tanger.ecologie@email.com','$2a$10$u1jMOmpLMTg3AJBNybvuM.6GHwIp0B6eTw9fu74cHcr7dcRczskae','','/assets/associations.jpg','ACTIF','2026-10-10 23:57:02.000000'),(4,'2026-10-10 23:57:02.000000','lien.generations@email.com','$2a$10$U7wZSl9N.Kv6s3UiWy4DvukYP6XAsAgPtL69zoYPTwqz4eBy9qpaS','','/assets/associations.jpg','ACTIF','2026-10-10 23:57:02.000000'),(5,'2026-10-11 00:02:18.000000','raihana.hamdane@gmail.com','$2a$10$er62ZyhzzzJp239Xufj93ebTCoweiZE8qi.VIxA2HLD9qwq7v0NZa','','https://res.cloudinary.com/dam3isgtd/image/upload/v1791676913/dshpvhvsbnizuh8v2tod.jpg','ACTIF','2026-10-17 23:42:36.000000'),(6,'2026-10-11 22:20:10.000000','mohito.raihana@etu.uae.ac.ma','$2a$10$er62ZyhzzzJp239Xufj93ebTCoweiZE8qi.VIxA2HLD9qwq7v0NZa','','https://res.cloudinary.com/dam3isgtd/image/upload/v1795474687/t4d9cvxghqa8umty7brt.jpg','ACTIF','2026-11-23 22:58:11.000000'),(7,'2026-10-12 22:57:15.000000','raihanamohito@gmail.com','$2a$10$lGH1En2G5lgxcTn.X8adx.wkQgpwYbbGuz/YiNb5cCcpT2rZHTJAW','','https://res.cloudinary.com/dam3isgtd/image/upload/v1791845794/n9aapyxr0s9l0whgbkvm.png','ACTIF','2026-11-23 21:26:41.000000'),(8,'2026-10-17 23:46:02.000000','raihana.mohito1@gmail.com','$2a$10$8Ly0QBVPrJxiBKk4XwDUAeYjgzLntjFrmmNoPjq2BI3Tj8bPRszg.','','https://res.cloudinary.com/dam3isgtd/image/upload/v1792280739/tgwu9wgyztf30mf9i6hw.png','ACTIF','2026-10-17 23:46:02.000000'),(9,'2026-10-31 19:31:56.000000','raihana.mohito2@gmail.com','$2a$10$Ln4OPCe7awO8h7HN1x1BJewwSDrMaLn3YSYJDPvB/BXFTfrPkjq72','',NULL,'ACTIF','2026-10-31 19:31:57.000000'),(10,'2026-11-02 18:28:00.000000','oumaima.ameziane8@gmail.com','$2a$10$er62ZyhzzzJp239Xufj93ebTCoweiZE8qi.VIxA2HLD9qwq7v0NZa','','https://res.cloudinary.com/dam3isgtd/image/upload/v1796680903/rghjcuf7ivsuucrwsdiw.png','ACTIF','2026-12-07 22:02:27.000000'),(11,'2026-11-23 22:54:42.000000','mohitoraihana50@gmail.com','$2a$10$PXYee/OAMH8NX5fiz9hrPucB.SO1KbEWcvzuY0vGQQp.Etn9JkCD.','','https://res.cloudinary.com/dam3isgtd/image/upload/v1795474438/h1mjqvdjv7smo1eontx3.jpg','ACTIF','2026-12-07 20:53:40.000000'),(12,'2026-12-07 21:17:35.000000','oumaima.ameziane@etu.uae.ac.ma','$2a$10$lNVByMe4Kfru27H95kIaAeSS4Eo0Ghl9Uv2kD3xXxgvGLjD2Ekepq','','https://res.cloudinary.com/dam3isgtd/image/upload/v1796678183/ryjyhliwc6jmxxtqdg3v.png','ACTIF','2026-12-07 21:17:36.000000'),(13,'2026-12-07 22:25:32.000000','yasmine@example.ma','$2a$10$3/mPYGu470GJgCkzVmPg9uVdndJCQWlcmvMI0ETiSONEFYJF7j20.','',NULL,'ACTIF','2026-12-07 22:25:32.000000');
/*!40000 ALTER TABLE `utilisateur` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'benevolat_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-09  0:19:58
