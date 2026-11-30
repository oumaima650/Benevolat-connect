-- =====================================================================
-- Confirmation de présence (rappel 24 h + remplacement) et avis après mission
-- À exécuter une fois sur benevolat_db AVANT de démarrer le backend.
-- Idempotent : peut être relancé sans erreur.
-- Noms en snake_case : Hibernate convertit @Column(name = "statutPresence") en statut_presence.
-- =====================================================================

DROP PROCEDURE IF EXISTS add_column_if_missing;

DELIMITER $$
CREATE PROCEDURE add_column_if_missing(IN tbl VARCHAR(64), IN col VARCHAR(64), IN def VARCHAR(255))
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND LOWER(TABLE_NAME) = LOWER(tbl) AND COLUMN_NAME = col
    ) THEN
        SET @ddl = CONCAT('ALTER TABLE ', tbl, ' ADD COLUMN ', col, ' ', def);
        PREPARE stmt FROM @ddl;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END$$
DELIMITER ;

-- ---------------------------------------------------------------------
-- 1. Confirmation de présence
-- ---------------------------------------------------------------------
CALL add_column_if_missing('inscription', 'statut_presence',
    "ENUM('EN_ATTENTE','CONFIRMEE','DECLINEE','SANS_REPONSE') NULL");
-- Jeton secret des boutons de l'e-mail (« Je serai là » / « Je ne peux plus venir »)
CALL add_column_if_missing('inscription', 'jeton_presence', 'VARCHAR(64) NULL UNIQUE');
-- Place réservée et proposée à un bénévole de la liste d'attente jusqu'à cette date
CALL add_column_if_missing('inscription', 'proposition_expire_le', 'DATETIME(6) NULL');

-- ---------------------------------------------------------------------
-- 2. Avis : le bénévole note la mission, l'association note le bénévole
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS avis (
    id_avis        BIGINT NOT NULL AUTO_INCREMENT,
    id_inscription BIGINT NOT NULL,
    auteur         ENUM('BENEVOLE','ASSOCIATION') NOT NULL,
    note           INT NOT NULL,
    commentaire    VARCHAR(1000) NULL,
    date_avis      DATETIME(6) NOT NULL,
    PRIMARY KEY (id_avis),
    CONSTRAINT uq_avis_inscription_auteur UNIQUE (id_inscription, auteur),
    CONSTRAINT fk_avis_inscription FOREIGN KEY (id_inscription) REFERENCES inscription (id_inscription),
    CONSTRAINT ck_avis_note CHECK (note BETWEEN 1 AND 5)
);

DROP PROCEDURE IF EXISTS add_column_if_missing;
