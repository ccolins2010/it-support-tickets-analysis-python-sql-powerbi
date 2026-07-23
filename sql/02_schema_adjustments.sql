/* =============================================================================
   PROJET : IT Support Tickets Analysis
   FICHIER : 02_schema_adjustments.sql
   BASE DE DONNÉES : it_support_tickets_db
   TABLE PRINCIPALE : support_tickets

   OBJECTIF :
   Appliquer les ajustements de structure validés après les contrôles
   réalisés dans le fichier 01_data_exploration.sql.
   ============================================================================= */

/* =============================================================================
   1. AJUSTEMENTS DE STRUCTURE VALIDÉS
   ============================================================================= */

-- Les contrôles réalisés dans 01_data_exploration.sql ont confirmé que :
--
-- - ticket_id ne contient aucun doublon ;
-- - ticket_id ne contient aucune valeur NULL ;
-- - ticket_created_date et ticket_resolved_date utilisent le format YYYY-MM-DD ;
-- - aucune date manquante ni incohérence chronologique n'a été détectée.
--
-- Les ajustements suivants sont donc justifiés :
--
-- 1. Conversion de ticket_created_date en type DATE.
-- 2. Conversion de ticket_resolved_date en type DATE.
-- 3. Ajout d'une clé primaire sur ticket_id.


/* =============================================================================
   2. CONVERSION DE LA DATE DE CRÉATION
   ============================================================================= */

-- Conversion de ticket_created_date du type texte vers le type DATE.
-- Les valeurs existantes utilisent le format YYYY-MM-DD

ALTER TABLE support_tickets
ALTER COLUMN ticket_created_date TYPE DATE
USING ticket_created_date::DATE;

-- Résultat :
-- La conversion de ticket_created_date du type texte vers le type DATE
-- a été exécutée avec succès.

-- Interprétation :
-- La colonne ticket_created_date est désormais stockée comme une vraie date
-- dans PostgreSQL.
-- La valeur "Updated Rows : 0" est normale, car ALTER TABLE modifie la
-- structure de la table et non le contenu des lignes.


/* =============================================================================
   3. CONVERSION DE LA DATE DE RÉSOLUTION
   ============================================================================= */

-- Conversion de ticket_resolved_date du type texte vers type DATE
-- les valeurs existantes utilisent le format YYYY-MM-DD

ALTER TABLE support_tickets 

ALTER COLUMN ticket_resolved_date TYPE DATE
USING ticket_resolved_date::DATE;

-- Résultat :
-- La conversion de ticket_resolved_date du type texte vers le type DATE
-- a été exécutée avec succès.

-- Interprétation :
-- La colonne ticket_resolved_date est désormais stockée comme une vraie date
-- dans PostgreSQL.
-- La valeur "Updated Rows : 0" est normale, car ALTER TABLE modifie la
-- structure de la table et non le contenu des lignes.


/* =============================================================================
   4. AJOUT DE LA CLÉ PRIMAIRE
   ============================================================================= */

-- Ajout d'une clé primaire sur ticket_id
-- les Contrôles précédents ont confirmé l'absence de doublon et valeur NULL

ALTER TABLE support_tickets 
ADD CONSTRAINT pk_support_tickets
PRIMARY KEY (ticket_id);

-- Résultat :
-- La clé primaire pk_support_tickets a été ajoutée avec succès
-- sur la colonne ticket_id.

-- Interprétation :
-- La colonne ticket_id est désormais identifiée comme la clé primaire
-- de la table support_tickets.
-- PostgreSQL garantit maintenant qu'un ticket_id ne peut être ni NULL
-- ni dupliqué.
--
-- La valeur "Updated Rows : 0" est normale, car ALTER TABLE modifie
-- la structure de la table et non le contenu des lignes.


/* 
=============================================================================
   5. VÉRIFICATION DES AJUSTEMENTS APPLIQUÉS
   ============================================================================= */

-- 5.1 VÉRIFICATION DU TYPE DES COLONNES DE DATES APRÈS CONVERSION

SELECT 
column_name,
data_type,
is_nullable 

FROM information_schema.COLUMNS
WHERE table_schema = 'public'
AND table_name = 'support_tickets'

AND column_name IN  ('ticket_created_date', 'ticket_resolved_date')

ORDER BY column_name;

-- Résultat :
-- Les colonnes ticket_created_date et ticket_resolved_date sont toutes deux
-- enregistrées avec le type DATE.
-- Les deux colonnes autorisent toujours théoriquement les valeurs NULL.

-- Interprétation :
-- Les conversions des deux colonnes de dates ont été appliquées avec succès.
-- Les dates pourront désormais être utilisées directement dans les filtres,
-- les regroupements temporels et les calculs SQL.
--
-- L'autorisation de valeurs NULL ne remet pas en cause les contrôles réalisés :
-- aucune date manquante n'a été détectée dans les données actuelles.


-- 5.2 VÉRIFICATION DE LA CONTRAINTE CLÉ PRIMAIRE

SELECT
    tc.constraint_name,
    tc.constraint_type,
    kcu.column_name
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
   AND tc.table_schema = kcu.table_schema
   AND tc.table_name = kcu.table_name
WHERE tc.table_schema = 'public'
  AND tc.table_name = 'support_tickets'
  AND tc.constraint_type = 'PRIMARY KEY'
  AND kcu.column_name = 'ticket_id';

-- Résultat :
-- La contrainte pk_support_tickets est bien enregistrée comme une PRIMARY KEY
-- sur la colonne ticket_id.

-- Interprétation :
-- La clé primaire a été appliquée correctement.
-- PostgreSQL garantit désormais que chaque ticket possède un identifiant unique
-- et non NULL.


-- 5.3 VÉRIFICATION DU NOMBRE DE TICKETS APRÈS LES AJUSTEMENTS DE STRUCTURES

SELECT 
COUNT(*) AS total_tickets_after_adjsutments
FROM support_tickets;


-- Résultat :
-- La table support_tickets contient toujours 200 000 tickets après
-- les ajustements de structure.

-- Interprétation :
-- Les conversions des colonnes de dates et l'ajout de la clé primaire
-- n'ont entraîné aucune suppression de données.
-- La structure de la table est désormais prête pour les étapes
-- de préparation et d'analyse.



/* =============================================================================
   6. SYNTHÈSE DES AJUSTEMENTS APPLIQUÉS
   ============================================================================= */

-- Ajustements appliqués avec succès :
--
-- - ticket_created_date a été convertie du type texte vers le type DATE.
-- - ticket_resolved_date a été convertie du type texte vers le type DATE.
-- - La clé primaire pk_support_tickets a été ajoutée sur ticket_id.
--
-- Vérifications finales :
--
-- - Les deux colonnes de dates sont bien enregistrées avec le type DATE.
-- - ticket_id est bien identifié comme clé primaire.
-- - La table contient toujours 200 000 tickets.
--
-- La table support_tickets est maintenant prête pour la préparation
-- des données et la création des vues d'analyse dans
-- 03_data_cleaning_preparation.sql.


