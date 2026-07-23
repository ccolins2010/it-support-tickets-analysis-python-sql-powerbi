/* =============================================================================
   PROJET : IT Support Tickets Analysis
   FICHIER : 03_analysis_preparation.sql
   BASE DE DONNÉES : it_support_tickets_db
   TABLE SOURCE : support_tickets
   VUE ANALYTIQUE : vw_support_ticket_analysis

   OBJECTIF :
   Créer une vue analytique détaillée à partir de la table support_tickets.

   Cette vue ne modifie pas les données sources.
   Elle centralise les champs et indicateurs réutilisables pour les analyses,
   les KPI et le futur dashboard Power BI.
   ============================================================================= */

/* =============================================================================
   1. PRINCIPES DE LA COUCHE ANALYTIQUE
   ============================================================================= */

-- Les transformations de nettoyage ont été réalisées dans Python.
-- Les contrôles qualité et les ajustements de structure ont été réalisés
-- dans 01_data_exploration.sql et 02_schema_adjustments.sql.
--
-- La table support_tickets reste la source de référence :
-- une ligne correspond à un ticket.
--
-- La vue vw_support_ticket_analysis conservera également une ligne
-- par ticket.
--
-- Elle regroupera les champs nécessaires aux analyses récurrentes,
-- notamment les indicateurs de SLA, d'escalade et de période mensuelle.
--
-- Les KPI seront ensuite calculés à partir de cette vue dans
-- 04_kpi_analysis.sql.

/* =============================================================================
   2. PÉRIMÈTRE DE LA VUE ANALYTIQUE
   ============================================================================= */

-- La vue vw_support_ticket_analysis conservera une ligne par ticket.
-- Elle servira de source commune pour les KPI SQL, les analyses métier
-- et le futur dashboard Power BI.
--
-- La vue inclura :
--
-- - les identifiants et dates du ticket ;
-- - une date mensuelle dérivée de ticket_created_date ;
-- - les dimensions opérationnelles : produit, catégorie, priorité, statut,
--   canal de contact et région ;
-- - les informations clients utiles : type d'abonnement, segment, âge,
--   genre, ancienneté et nombre de tickets précédents ;
-- - les mesures de performance : délais de réponse et de résolution,
--   satisfaction client et complexité ;
-- - les indicateurs booléens et numériques relatifs au SLA et aux escalades.
--
-- Les colonnes texte escalated et sla_breached ne seront pas reprises,
-- car les colonnes booléennes is_escalated et is_sla_breached sont
-- plus adaptées aux analyses.
--
-- Les champs de texte libre issue_description et resolution_notes ne seront
-- pas inclus, car le projet ne couvre pas l'analyse textuelle.
--
-- Les colonnes temporelles dérivées dans Python ne seront pas reprises.
-- Les périodes nécessaires seront calculées à partir de ticket_created_date,
-- qui est désormais stockée au type DATE.


/* =============================================================================
   3. CRÉATION DE LA VUE ANALYTIQUE
   ============================================================================= */

-- 3.1 PRÉVISUALISATION DE LA REQUÊTE QUI SERVIRA DE BASE À LA VUE.
-- La requête conserve une ligne par ticket et prépare les champs
-- réutilisables pour les KPI, les analyses métier et Power BI.

SELECT 
-- Identifiants et période d'analyse
ticket_id,
ticket_created_date,
ticket_resolved_date,

DATE_TRUNC('month', ticket_created_date)::DATE AS created_month,

-- Dimensions opérationnelles
product,
category,
priority,
status,
channel,
region,

-- Informations client
subscription_type,
customer_segment,
customer_age,
customer_gender,
customer_tenure_months,
previous_tickets,

-- Mesures de performance
first_response_time_hours,
resolution_time_hours,
customer_satisfaction_score,
issue_complexity_score,

-- Indicateurs SLA et escalade
is_sla_breached,
is_escalated,

CASE
	WHEN is_sla_breached = TRUE THEN 1 ELSE 0
END AS sla_breached_flag,

CASE 
	WHEN is_escalated = TRUE THEN 1 ELSE 0 
END AS escalation_flag

FROM support_tickets
LIMIT 10;

-- Résultat :
-- La requête affiche un échantillon de 10 tickets avec les champs
-- sélectionnés pour la future vue analytique.
--
-- La colonne created_month correspond au premier jour du mois de création
-- de chaque ticket.
-- Par exemple, un ticket créé le 2023-05-17 est associé à la période
-- mensuelle 2023-05-01.
--
-- Les indicateurs numériques sont cohérents avec les colonnes booléennes :
-- - is_sla_breached = TRUE correspond à sla_breached_flag = 1 ;
-- - is_sla_breached = FALSE correspond à sla_breached_flag = 0 ;
-- - is_escalated = TRUE correspond à escalation_flag = 1 ;
-- - is_escalated = FALSE correspond à escalation_flag = 0.

-- Interprétation :
-- La requête conserve une ligne par ticket et prépare les champs réutilisables
-- pour les futurs KPI, les analyses métier et Power BI.
--
-- created_month facilitera les regroupements mensuels.
-- sla_breached_flag et escalation_flag faciliteront le calcul de taux,
-- notamment avec AVG() ou SUM().
--
-- Les colonnes booléennes sont également conservées pour permettre des filtres
-- directs sur les tickets ayant dépassé le SLA ou ayant été escaladés.


-- 3.2 CRÉATION DE LA VUE ANALYTIQUE RÉUTILISABLE.
-- La vue conserve une ligne par ticket et ne modifie pas la table source.

-- Suppression de la première version incomplète de la vue.
DROP VIEW vw_support_ticket_analysis;

-- Création de la version complète de la vue analytique.
CREATE VIEW vw_support_ticket_analysis AS
SELECT
    -- Identifiants et période d'analyse
    ticket_id,
    ticket_created_date,
    ticket_resolved_date,
    DATE_TRUNC('month', ticket_created_date)::DATE AS created_month,

    -- Dimensions opérationnelles
    product,
    category,
    priority,
    status,
    channel,
    region,

    -- Informations client
    subscription_type,
    customer_segment,
    customer_age,
    customer_gender,
    customer_tenure_months,
    previous_tickets,

    -- Mesures de performance
    first_response_time_hours,
    resolution_time_hours,
    customer_satisfaction_score,
    issue_complexity_score,

    -- Indicateurs SLA et escalade
    is_sla_breached,
    is_escalated,

    CASE
        WHEN is_sla_breached = TRUE THEN 1
        ELSE 0
    END AS sla_breached_flag,

    CASE
        WHEN is_escalated = TRUE THEN 1
        ELSE 0
    END AS escalation_flag
FROM support_tickets;


--3.3 VÉRIFICATION DU CONTENU DE LA VUE ANALYTIQUE

SELECT * FROM vw_support_ticket_analysis
LIMIT 10;

-- Résultat :
-- L'échantillon affiché confirme que la vue contient les colonnes attendues :
-- les dates, les dimensions opérationnelles, les informations client,
-- les mesures de performance et les indicateurs SLA et escalade.
--
-- La colonne created_month correspond au premier jour du mois de création
-- du ticket.
-- Par exemple, un ticket créé le 2023-02-18 possède created_month = 2023-02-01.
--
-- Les indicateurs numériques sont cohérents avec les colonnes booléennes :
-- - is_sla_breached = TRUE correspond à sla_breached_flag = 1 ;
-- - is_sla_breached = FALSE correspond à sla_breached_flag = 0 ;
-- - is_escalated = TRUE correspond à escalation_flag = 1 ;
-- - is_escalated = FALSE correspond à escalation_flag = 0.

-- Interprétation :
-- La vue vw_support_ticket_analysis restitue correctement les données
-- sélectionnées depuis la table support_tickets.
--
-- Les champs calculés created_month, sla_breached_flag et escalation_flag
-- sont disponibles et pourront être réutilisés dans les KPI, les analyses
-- métier et le dashboard Power BI.


-- 3.4 VÉRIFICATION DU VOLUME DE DONNÉES DE LA VUE

SELECT
count (*) AS number_of_rows
FROM vw_support_ticket_analysis;

-- Résultat :
-- La vue vw_support_ticket_analysis contient 200 000 lignes.

-- Interprétation :
-- Le nombre de lignes de la vue est identique à celui de la table source
-- support_tickets.
--
-- La vue conserve donc une ligne par ticket.
-- Aucun ticket n'a été supprimé, filtré ou dupliqué lors de sa création.
--
-- La vue peut être utilisée comme source fiable pour les futurs KPI,
-- les analyses métier et le dashboard Power BI.



/* =============================================================================
   4. SYNTHÈSE DE LA PRÉPARATION ANALYTIQUE
   ============================================================================= */

-- La vue vw_support_ticket_analysis a été créée avec succès.
--
-- Elle conserve une ligne par ticket et contient 200 000 lignes,
-- soit le même volume que la table source support_tickets.
--
-- La vue centralise les champs utiles aux analyses :
--
-- - les identifiants et dates des tickets ;
-- - la période mensuelle created_month ;
-- - les dimensions opérationnelles et client ;
-- - les mesures de performance du support ;
-- - les indicateurs liés au SLA et aux escalades.
--
-- Les champs created_month, sla_breached_flag et escalation_flag
-- ont été ajoutés pour simplifier les futurs calculs de KPI.
--
-- La table support_tickets reste la source de référence.
-- La vue vw_support_ticket_analysis constitue la couche analytique
-- réutilisable pour les KPI SQL, les analyses métier et Power BI.
--
-- Le fichier suivant, 04_kpi_analysis.sql, utilisera cette vue
-- pour calculer les principaux indicateurs de performance du support.

