/* =============================================================================
   PROJET : IT Support Tickets Analysis
   FICHIER : 01_data_exploration.sql
   BASE DE DONNÉES : it_support_tickets_db
   TABLE PRINCIPALE : public.support_tickets

   OBJECTIF :
   Explorer la table support_tickets après l'import du fichier CSV,
   vérifier la qualité des données et identifier les éventuels
   ajustements de structure nécessaires avant les analyses métier.
   ============================================================================= */

/* ==============================================================
   1. VALIDATION DU CONTEXTE DE TRAVAIL
   ==============================================================
*/
-- Vérification de la base de données et du schéma actuellement utilisés

SELECT 
current_database() AS database_name,
current_schema() AS schema_name;

-- Résultat :
-- La requête confirme que le script est exécuté dans la base
-- it_support_tickets_db et dans le schéma public.

-- Interprétation :
-- La connexion est correctement configurée.
-- Les prochaines requêtes seront exécutées sur la table public.support_tickets.

/* =============================================================================
   2. PREVISUALISATION DE LA TABLE IMPORTEE
   ============================================================================= */

-- Affichage des 10 premièrs lignes de la table support tickets
-- Vérification visuelle de la structure et du contenu importé.

SELECT * FROM support_tickets
LIMIT 10;

-- ou
SELECT * FROM public.support_tickets

LIMIT 10;

-- Résultat :
-- Les 10 premières lignes de la table public.support_tickets sont correctement affichées.
-- Les principales colonnes métier, comme category, priority, status et channel,
-- contiennent des valeurs exploitables.

-- Interprétation :
-- La prévisualisation confirme que les données ont été importées avec succès
-- dans la table public.support_tickets.
-- La structure visible correspond globalement au fichier CSV nettoyé.


/* =============================================================================
   3. COMPTAGE DES LIGNES
   ============================================================================= */

-- Comptage du nombre total de tickets présents dans la table support_tickets

SELECT 
count(*) AS total_tickets
FROM support_tickets;

-- Résultat :
-- La table support_tickets contient 200 000 tickets.

-- Interprétation :
-- Le nombre de lignes importées dans PostgreSQL correspond au nombre de lignes
-- présent dans le fichier CSV nettoyé et validé dans Python.
-- L'import des données est donc cohérent.


/* =============================================================================
   4. VÉRIFICATION DES TYPES DE DONNÉES
   ============================================================================= */

-- Afficha des types SQL attribués aux colonnes de la table support_tickets.
-- Cette étape permet d'identifier les éventuels ajustements de structures néccessaires.

SELECT 
column_name,
data_type,
character_maximum_length,
is_nullable 

FROM information_schema.COLUMNS

WHERE table_schema = 'public'
AND table_name = 'support_tickets'

ORDER BY ordinal_position;

-- Résultat :
-- La table support_tickets contient 38 colonnes.
--
-- Les colonnes numériques customer_age, customer_tenure_months,
-- previous_tickets, customer_satisfaction_score, issue_complexity_score,
-- created_year, created_month et created_quarter sont importées en INTEGER.
--
-- Les colonnes first_response_time_hours et resolution_time_hours
-- sont importées en REAL.
--
-- Les colonnes is_escalated et is_sla_breached sont correctement
-- importées en BOOLEAN.
--
-- Les colonnes ticket_created_date et ticket_resolved_date sont
-- importées en CHARACTER VARYING, donc sous forme de texte.
--
-- Les colonnes escalated et sla_breached sont également importées
-- en CHARACTER VARYING, ce qui correspond aux valeurs brutes Yes / No.
--
-- Les colonnes temporelles dérivées created_year, created_month
-- et created_quarter possèdent des types numériques cohérents.
--
-- Les colonnes created_month_name, created_year_month,
-- created_day_of_week, first_response_time_bucket et
-- resolution_time_bucket sont importées en CHARACTER VARYING,
-- ce qui est cohérent avec leur rôle de libellés ou de segments.
--
-- Toutes les colonnes autorisent actuellement les valeurs NULL.

-- Interprétation :
-- La majorité des types de données créés automatiquement sont cohérents
-- avec le contenu métier des colonnes.
--
-- Les colonnes is_escalated et is_sla_breached peuvent être utilisées
-- directement dans les analyses SQL, car elles sont déjà de type BOOLEAN.
--
-- Les colonnes ticket_created_date et ticket_resolved_date devront être
-- contrôlées plus précisément, car elles sont actuellement stockées sous
-- forme de texte alors qu'elles représentent des dates.
--
-- La colonne ticket_id est correctement importée en INTEGER, mais son
-- unicité et l'absence de valeurs NULL devront être vérifiées avant
-- d'ajouter une clé primaire.
--
-- Aucun ajustement de structure ne sera appliqué à ce stade.
-- Les corrections éventuelles seront décidées uniquement après les
-- contrôles de qualité des données.

/* =============================================================================
   5. VÉRIFICATION DES DOUBLONS
   ============================================================================= */

-- Vérification des identifiants ticket_id présents plusieurs fois.
-- Un ticket_id doit correspondre à un ticket unique

SELECT 
ticket_id,
COUNT(*) AS number_of_rows

FROM support_tickets
GROUP BY ticket_id
HAVING COUNT(*) > 1
ORDER BY number_of_rows DESC, ticket_id;

-- Résultat :
-- Aucun ticket_id dupliqué n'a été détecté dans la table support_tickets.

-- Interprétation :
-- Chaque ticket_id apparaît une seule fois dans la table.
-- La colonne ticket_id peut donc être envisagée comme une future clé primaire,
-- sous réserve de vérifier également qu'elle ne contient aucune valeur NULL.


/* =============================================================================
   6. VÉRIFICATION DES VALEURS NULL SUR TICKET_ID
   ============================================================================= */

-- 6.1 Comptage des tickets dont l'identifiant ticket_id est manquant.
-- Un ticket_id ne doit pas être NULL pour pouvoir devenir une clé primaire

SELECT 

COUNT(*) AS null_ticket_ids

FROM support_tickets
WHERE ticket_id IS NULL;

-- Résultat :
-- Aucun ticket_id NULL n'a été détecté dans la table support_tickets.

-- Interprétation :
-- Chaque ticket possède un identifiant renseigné.
-- Associé à l'absence de doublons vérifiée précédemment, ce résultat confirme
-- que ticket_id respecte les conditions nécessaires pour devenir une clé primaire.
-- La contrainte de clé primaire sera ajoutée plus tard dans
-- 00_schema_adjustments.sql, après la fin des contrôles qualité.

-- 6.2 Vérification des valeurs NULL dans les colonnes métier essentielles.
-- Cette étape permet de vérifier que les colonnes utilisées dans les analyses
-- et les KPI ne contiennent pas de valeurs manquantes.

-- 6.2 Vérification des valeurs NULL dans les colonnes métier essentielles.
-- Cette étape permet de vérifier que les colonnes utilisées dans les analyses
-- et les KPI ne contiennent pas de valeurs manquantes.

SELECT
    COUNT(*) AS total_tickets,

    COUNT(*) FILTER (WHERE product IS NULL) AS null_product,
    COUNT(*) FILTER (WHERE category IS NULL) AS null_category,
    COUNT(*) FILTER (WHERE priority IS NULL) AS null_priority,
    COUNT(*) FILTER (WHERE status IS NULL) AS null_status,
    COUNT(*) FILTER (WHERE channel IS NULL) AS null_channel,
    COUNT(*) FILTER (WHERE region IS NULL) AS null_region,

    COUNT(*) FILTER (
        WHERE customer_satisfaction_score IS NULL
    ) AS null_customer_satisfaction_score,

    COUNT(*) FILTER (
        WHERE first_response_time_hours IS NULL
    ) AS null_first_response_time_hours,

    COUNT(*) FILTER (
        WHERE resolution_time_hours IS NULL
    ) AS null_resolution_time_hours,

    COUNT(*) FILTER (
        WHERE is_escalated IS NULL
    ) AS null_is_escalated,

    COUNT(*) FILTER (
        WHERE is_sla_breached IS NULL
    ) AS null_is_sla_breached
FROM support_tickets;

-- Résultat :
-- La table support_tickets contient 200 000 tickets.
-- Aucune valeur NULL n'a été détectée dans les colonnes métier essentielles
-- contrôlées : product, category, priority, status, channel, region,
-- customer_satisfaction_score, first_response_time_hours,
-- resolution_time_hours, is_escalated et is_sla_breached.

-- Interprétation :
-- Les principales colonnes utilisées pour les analyses, les KPI et le futur
-- dashboard Power BI sont complètes.
-- L'import PostgreSQL est cohérent avec les contrôles de valeurs manquantes
-- réalisés précédemment dans Python.


/* =============================================================================
   7. VÉRIFICATION DES COLONNES DE DATES
   ============================================================================= */

-- 7.1 Affichage d'un échantillon des dates importées.
-- Vérification visuelle du format des dates avant toute conversion.

SELECT 
ticket_created_date,
ticket_resolved_date

FROM support_tickets
LIMIT 10;

-- Résultat :
-- L'échantillon affiché montre que les colonnes ticket_created_date
-- et ticket_resolved_date utilisent le format YYYY-MM-DD.
--
-- Les valeurs observées ne contiennent pas d'heure.
-- Dans les lignes affichées, la date de résolution est égale ou postérieure
-- à la date de création.

-- Interprétation :
-- Le format observé est cohérent avec des colonnes de type DATE.
-- Cependant, cet échantillon ne permet pas encore de confirmer que toutes
-- les lignes de la table contiennent une date renseignée et valide.
-- Des contrôles complémentaires sont nécessaires avant toute conversion.


-- 7.2 Comptage des valeurs NULL dans les colonnes dates.
-- Vérification de la présence de dates manquantes avant toute conversion.

SELECT 

COUNT(*) AS total_tickets,

COUNT(*) FILTER (WHERE ticket_created_date IS NULL) AS null_ticket_created_date,
COUNT(*) FILTER (WHERE ticket_resolved_date IS NULL) AS null_ticket_resolved_date

FROM support_tickets;

-- Résultat :
-- La table support_tickets contient 200 000 tickets.
-- Aucune valeur NULL n'a été détectée dans ticket_created_date
-- ni dans ticket_resolved_date.

-- Interprétation :
-- Toutes les lignes possèdent une date de création et une date de résolution.
-- Les deux colonnes peuvent donc être contrôlées puis converties en DATE
-- sans risque de perdre des valeurs NULL.


-- 7.3 Vérification de la plage temporelle couverte par les tickets.
-- Identification des dates minimales et maximakes avant la conversion en DATE.

SELECT 

MIN(ticket_created_date) AS earliest_ticket_created_date,
MAX(ticket_created_date) AS latest_ticket_created_date,

MIN(ticket_resolved_date) AS earliest_ticket_resolved_date,
MAX(ticket_resolved_date) AS latest_ticket_resolved_date

FROM support_tickets;

-- Résultat :
-- Les tickets ont été créés entre le 2022-01-01 et le 2024-12-31.
-- Les tickets ont été résolus entre le 2022-01-01 et le 2025-01-14.

-- Interprétation :
-- La période de création couvre trois années complètes, de 2022 à 2024.
-- La date de résolution maximale est postérieure à la dernière date de création,
-- ce qui est cohérent avec des tickets créés en fin d'année 2024 et résolus
-- au début de l'année 2025.
--
-- Le format YYYY-MM-DD permet ici à MIN() et MAX() de retourner correctement
-- les dates les plus anciennes et les plus récentes, même si les colonnes
-- sont encore stockées sous forme de texte.


-- 7.4 Vérification de la cohérence chronologique des dates.
-- Comptage des tickets dont la date de résolution est antérieure
- à la date création.

SELECT 
COUNT(*) AS resolved_before_created_count

FROM support_tickets
WHERE ticket_resolved_date < ticket_created_date;

-- Résultat :
-- Aucun ticket dont la date de résolution est antérieure à la date
-- de création n'a été détecté.

-- Interprétation :
-- La chronologie des tickets est cohérente : chaque ticket est créé
-- avant ou le même jour que sa résolution.
--
-- Les colonnes ticket_created_date et ticket_resolved_date peuvent donc
-- être converties en type DATE sans incohérence chronologique identifiée.


/* =============================================================================
   8. VÉRIFICATION DES VALEURS CATÉGORIELLES
   ============================================================================= */

-- 8.1 Affichage des différentes valeurs présentes dans la colonne priority
-- Cette étape permet de vérifier que les niveaux de priorité sont cohérents.

SELECT DISTINCT priority 
FROM support_tickets 
ORDER BY priority;

-- Résultat :
-- La colonne priority contient quatre niveaux de priorité :
-- High, Low, Medium et Urgent.
--
-- Aucune valeur inattendue, doublon de libellé ou différence de casse
-- n'a été détectée.

-- Interprétation :
-- Les niveaux de priorité sont cohérents et pourront être utilisés
-- directement dans les analyses SQL et les futurs KPI.


-- 8.2 Affichage des différentes valeurs présentes dans la colonne status.
-- Cette étape permet de vérifier que les statuts des tickets sont cohérents.

SELECT DISTINCT 
status 
FROM support_tickets
ORDER BY status;-- Résultat :
-- La colonne status contient cinq statuts :
-- Closed, In Progress, Open, Pending Customer et Resolved.
--
-- Aucune valeur inattendue, différence de casse ou variation de libellé
-- n'a été détectée.

-- Interprétation :
-- Les statuts des tickets sont cohérents et peuvent être utilisés
-- directement dans les analyses SQL, notamment pour distinguer les tickets
-- ouverts, en cours de traitement, en attente client, résolus et clôturés.


-- 8.3 Affichage des différentes valeurs présentes dans la colonne channel.
-- Cette étape permet de vérifier que les statuts des tickets sont cohérents.

SELECT DISTINCT 
channel
FROM support_tickets 
ORDER BY channel;

-- Résultat :
-- La colonne channel contient cinq canaux de contact :
-- Chat, Email, Phone, Social Media et Web Form.
--
-- Aucune valeur inattendue, différence de casse ou variation de libellé
-- n'a été détectée.

-- Interprétation :
-- Les canaux de contact sont cohérents et pourront être utilisés
-- directement pour comparer les volumes de tickets, les délais,
-- les dépassements SLA et les escalades.


-- 8.4 Affichage des différentes valeurs présentes dans la colonne category.
-- Cette étape permet de vérifier que les statuts des tickets sont cohérents.

SELECT DISTINCT 
category
FROM support_tickets
ORDER BY category;

-- Résultat :
-- La colonne category contient dix catégories de tickets :
-- Account Suspension, Bug Report, Data Sync Issue, Feature Request,
-- Login Issue, Payment Problem, Performance Issue, Refund Request,
-- Security Concern et Subscription Cancellation.
--
-- Aucune valeur inattendue, différence de casse ou variation de libellé
-- n'a été détectée.

-- Interprétation :
-- Les catégories de tickets sont cohérentes.
-- Elles pourront être utilisées directement pour analyser les volumes,
-- les délais de traitement, les dépassements SLA, les escalades
-- et la satisfaction client.


-- 8.5 Affichage des différentes valeurs présentes dans la colonne region.
-- Cette étape permet de vérifier que les statuts des tickets sont cohérents.

SELECT DISTINCT
region 
FROM support_tickets
ORDER BY region;

-- Résultat :
-- La colonne region contient six régions :
-- Africa, Asia, Australia, Europe, North America et South America.
--
-- Aucune valeur inattendue, différence de casse ou variation de libellé
-- n'a été détectée.

-- Interprétation :
-- Les régions sont cohérentes et pourront être utilisées directement
-- pour comparer les volumes de tickets, les délais, les dépassements SLA
-- et les escalades selon la zone géographique.


-- 8.6 Vérification de la cohérence entre les colonnes brutes
-- escalated / sla_breached et leurs équivalents booléens.

SELECT 
ticket_id,
escalated,
sla_breached,
is_escalated,
is_sla_breached 

FROM support_tickets

WHERE (escalated = 'Yes') IS DISTINCT FROM is_escalated
OR 
(sla_breached = 'Yes') IS DISTINCT FROM is_sla_breached;

-- Résultat :
-- Aucun écart n'a été détecté entre les colonnes brutes escalated
-- et sla_breached, ainsi que leurs équivalents booléens
-- is_escalated et is_sla_breached.

-- Interprétation :
-- Les colonnes booléennes ont été correctement créées à partir des valeurs
-- brutes Yes / No.
--
-- Les colonnes is_escalated et is_sla_breached peuvent être utilisées
-- directement dans les analyses SQL, notamment pour calculer les taux
-- d'escalade et de dépassement du SLA.

-- 8.7 Vérification des combinaisons de valeurs présentes dans les colonnes
-- escalated et sla_breached.
--
-- Cette étape permet de vérifier que les valeurs brutes utilisées dans les
-- deux colonnes sont cohérentes et correspondent aux libellés attendus.

SELECT DISTINCT
escalated,
sla_breached

FROM support_tickets
ORDER BY escalated, sla_breached;

-- Résultat :
-- Les colonnes escalated et sla_breached contiennent uniquement les valeurs
-- attendues : Yes et No.
--
-- Les quatre combinaisons possibles entre les deux colonnes sont présentes :
-- No / No, No / Yes, Yes / No et Yes / Yes.

-- Interprétation :
-- Les valeurs brutes des colonnes escalated et sla_breached sont cohérentes.
-- Elles peuvent être utilisées comme données de référence, tandis que les
-- colonnes booléennes is_escalated et is_sla_breached seront privilégiées
-- pour les calculs de taux et les analyses SQL.


/* =============================================================================
   9. VÉRIFICATION DE LA COHÉRENCE NUMÉRIQUE
   ============================================================================= */

-- Vérification des valeurs minimales et maximales des principales
-- colonnes numériques utilisées dans les analyses métier.

SELECT
    MIN(customer_age) AS min_customer_age,
    MAX(customer_age) AS max_customer_age,

    MIN(customer_tenure_months) AS min_customer_tenure_months,
    MAX(customer_tenure_months) AS max_customer_tenure_months,

    MIN(previous_tickets) AS min_previous_tickets,
    MAX(previous_tickets) AS max_previous_tickets,

    MIN(customer_satisfaction_score) AS min_customer_satisfaction_score,
    MAX(customer_satisfaction_score) AS max_customer_satisfaction_score,

    MIN(first_response_time_hours) AS min_first_response_time_hours,
    MAX(first_response_time_hours) AS max_first_response_time_hours,

    MIN(resolution_time_hours) AS min_resolution_time_hours,
    MAX(resolution_time_hours) AS max_resolution_time_hours,

    MIN(issue_complexity_score) AS min_issue_complexity_score,
    MAX(issue_complexity_score) AS max_issue_complexity_score
FROM support_tickets;

-- Résultat :
-- Les âges clients sont compris entre 18 et 75 ans.
-- L'ancienneté client est comprise entre 1 et 60 mois.
-- Le nombre de tickets précédents est compris entre 0 et 20.
--
-- Le score de satisfaction client est compris entre 1 et 5.
-- Le score de complexité des tickets est compris entre 1 et 10.
--
-- Le délai de première réponse est compris entre 0,5 et 72 heures.
-- Le délai de résolution est compris entre 1 et 240 heures.

-- Interprétation :
-- Les plages de valeurs observées sont cohérentes avec le sens métier
-- des colonnes analysées.
--
-- Aucune valeur négative ou manifestement incohérente n'a été détectée
-- dans les principales colonnes numériques.
--
-- Les colonnes numériques peuvent donc être utilisées directement
-- dans les analyses SQL, les KPI et le futur dashboard Power BI.


/* =============================================================================
   10. SYNTHÈSE DES CONTRÔLES QUALITÉ
   ============================================================================= */

-- Résumé des contrôles réalisés :
--
-- - La table support_tickets contient 200 000 tickets.
-- - Aucun ticket_id dupliqué n'a été détecté.
-- - Aucun ticket_id NULL n'a été détecté.
-- - Les principales colonnes métier contrôlées ne contiennent pas de valeurs NULL.
-- - Les valeurs catégorielles contrôlées sont cohérentes.
-- - Les colonnes booléennes is_escalated et is_sla_breached sont cohérentes
--   avec les colonnes brutes escalated et sla_breached.
-- - Les valeurs numériques contrôlées présentent des plages cohérentes.
-- - Les colonnes de dates utilisent le format YYYY-MM-DD.
-- - Aucune date manquante ni incohérence chronologique n'a été détectée.

-- Décisions relatives à la structure :
--
-- - ticket_id pourra devenir une clé primaire.
-- - ticket_created_date devra être convertie en DATE.
-- - ticket_resolved_date devra être convertie en DATE.
-- - Aucun autre ajustement de structure n'est nécessaire à ce stade.

