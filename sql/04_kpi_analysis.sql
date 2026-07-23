/* =============================================================================
   PROJET : IT Support Tickets Analysis
   FICHIER : 04_kpi_analysis.sql
   BASE DE DONNÉES : it_support_tickets_db
   SOURCE ANALYTIQUE : vw_support_ticket_analysis

   OBJECTIF :
   Calculer les principaux indicateurs de performance du support client
   à partir de la vue analytique vw_support_ticket_analysis.
   ============================================================================= */

/* =============================================================================
   1. DÉFINITION DES KPI ET SOURCE DE DONNÉES
   ============================================================================= */

-- Toutes les requêtes de ce fichier utilisent la vue
-- vw_support_ticket_analysis.
--
-- Les KPI seront calculés à partir des informations suivantes :
--
-- - volume de tickets ;
-- - taux de dépassement SLA ;
-- - taux d'escalade ;
-- - délais moyens de première réponse et de résolution ;
-- - satisfaction client moyenne ;
-- - évolution mensuelle des indicateurs ;
-- - comparaison des performances selon les dimensions opérationnelles.
--
-- Ce fichier calcule et présente les KPI.
-- L'interprétation métier détaillée sera réalisée dans
-- 05_business_insights.sql.


/* =============================================================================
   2. KPI GLOBAUX
   ============================================================================= */

-- 2.1 VOLUME TOTAL DE TICKETS

-- Comptage du nombre total de tickets disponibles dans la vue analytique.

SELECT 
COUNT(*) AS total_tickets
FROM vw_support_ticket_analysis;

-- Résultat :
-- La vue vw_support_ticket_analysis contient 200 000 tickets.

-- Interprétation :
-- Le volume total de tickets constitue la base de référence
-- pour interpréter les autres KPI du support.


-- 2.2 TAUX DE DEPASSEMENT SLA

-- Calcul du nombre et du taux de tickets ayant dépassé le SLA.

SELECT 
COUNT(*) AS total_tickets,
SUM(sla_breached_flag) AS total_sla_breached_flag,

round(
SUM(sla_breached_flag)* 100.0 /COUNT(*), 2) AS sla_breach_rate_percent

FROM vw_support_ticket_analysis

-- ou

SELECT 
COUNT(*) AS total_tickets,

SUM(sla_breached_flag) AS sla_breached_tickets,

ROUND(
AVG(sla_breached_flag) * 100.0, 2
) AS sla_breach_rate_percent

FROM vw_support_ticket_analysis;

-- Résultat :
-- Sur un total de 200 000 tickets, 100 043 tickets ont dépassé le SLA.
-- Le taux global de dépassement SLA est de 50,02 %.

-- Interprétation :
-- Environ un ticket sur deux dépasse le délai de service attendu.
--
-- Ce taux constitue un indicateur de référence pour les prochaines analyses
-- par période, catégorie, canal, priorité et région.
--
-- Aucun objectif SLA cible n'étant fourni dans le dataset, ce résultat décrit
-- la situation observée mais ne permet pas, à lui seul, de conclure que la
-- performance est bonne ou mauvaise.


-- 2.3 TAUX D'ESCALADE

-- Calcul du nombre et du taux de tickets ayant été escaladés.

SELECT 
COUNT(*) AS total_tickets,
SUM(escalation_flag) AS escalated_tickets,

ROUND(
SUM(escalation_flag) * 100.0 / COUNT(*), 2
) AS escalation_rate_percent

FROM vw_support_ticket_analysis;

-- ou

SELECT 
COUNT(*) AS total_tickets,
SUM(escalation_flag) AS total_escalation,

ROUND(
AVG(escalation_flag) * 100.0, 2) AS escalation_rate_percent

FROM vw_support_ticket_analysis;

-- Résultat :
-- Sur un total de 200 000 tickets, 100 421 tickets ont été escaladés.
-- Le taux global d'escalade est de 50,21 %.

-- Interprétation :
-- Environ un ticket sur deux a nécessité une escalade.
--
-- Ce taux servira de référence pour comparer les niveaux d'escalade
-- selon les périodes, les catégories, les canaux, les priorités
-- et les régions.
--
-- Aucun objectif ou seuil d'escalade n'étant fourni dans le dataset,
-- ce résultat décrit la situation observée sans permettre, à lui seul,
-- de conclure sur le niveau de performance.


--  2.4 DÉLAIS MOYENS DE PREMIÈRE RÉPONSE ET DE RÉSOLUTION

-- Calcul des délais moyens de prise en charge et de résolution des tickets.

SELECT 
COUNT(*) AS total_tickets,

ROUND(
AVG(first_response_time_hours)::NUMERIC, 2
) AS average_first_response_time_hours,

ROUND(
AVG(resolution_time_hours)::NUMERIC, 2
) AS average_resolution_time_hours

FROM vw_support_ticket_analysis;

-- Résultat :
-- Sur 200 000 tickets, le délai moyen de première réponse est de 36,31 heures.
-- Le délai moyen de résolution est de 120,54 heures.

-- Interprétation :
-- Les deux indicateurs mesurent des étapes différentes du traitement :
-- la première réponse correspond à la prise en charge initiale,
-- tandis que la résolution correspond au traitement complet du ticket.
--
-- Aucun objectif de délai n'étant fourni dans le dataset, ces résultats
-- décrivent le niveau observé mais ne permettent pas, à eux seuls,
-- de juger la performance comme bonne ou mauvaise.
--
-- Ils serviront de référence pour les comparaisons par période,
-- catégorie, canal, priorité et région.


-- 2.5 SATISFACTION CLIENT MOYENNE

-- Calcul de la note moyenne de satisfaction attribuée par les clients.

SELECT 
COUNT(*) AS total_tickets,

ROUND(
AVG(customer_satisfaction_score), 2
) AS average_customer_satisfaction_score

FROM vw_support_ticket_analysis;

-- Résultat :
-- Sur un total de 200 000 tickets, la note moyenne de satisfaction client
-- est de 3 sur 5.

-- Interprétation :
-- La satisfaction moyenne constitue un indicateur global de la qualité perçue
-- par les clients après le traitement de leur ticket.
--
-- Cette valeur servira de référence pour comparer la satisfaction selon
-- les périodes, les catégories, les canaux, les priorités et les régions.
--
-- Aucun objectif de satisfaction cible n'étant fourni dans le dataset,
-- ce résultat décrit le niveau observé sans permettre, à lui seul,
-- de conclure sur la qualité du support.



/* =============================================================================
   3. ÉVOLUTION MENSUELLE DES KPI
   ============================================================================= */

-- 3.1 VOLUME MENSUEL DE TICKETS

SELECT
created_month,
COUNT(*) AS total_tickets

FROM vw_support_ticket_analysis

GROUP BY created_month
ORDER BY created_month;

-- Résultat :
-- Le volume mensuel de tickets varie entre 5 017 et 5 820 tickets.
--
-- Le volume mensuel le plus élevé est observé en mai 2024,
-- avec 5 820 tickets créés.
--
-- Le volume mensuel le plus faible est observé en février 2023,
-- avec 5 017 tickets créés.
--
-- Les volumes mensuels restent globalement proches les uns des autres.

-- Interprétation :
-- Le volume de tickets ne présente pas de variation mensuelle majeure
-- sur la période analysée.
--
-- Les prochains KPI mensuels permettront de vérifier si les variations
-- de volume sont associées à des variations de SLA, d'escalade,
-- de délais de traitement ou de satisfaction client.


-- 3.2 TAUX MENSUEL DE DÉPASSEMENT SLA

-- Cacul du nombre et du taux de tickets ayant dépassé le SLA chaque mois.

SELECT 
created_month,
COUNT(*) AS total_tickets,
SUM(sla_breached_flag) AS sla_breached_tickets,

ROUND(
SUM(sla_breached_flag) * 100.0 / COUNT(*), 2
) AS sla_breach_rate_percent

FROM vw_support_ticket_analysis
GROUP BY created_month
ORDER BY created_month;

-- Résultat :
-- Le taux mensuel de dépassement SLA varie entre 48,33 % et 52,10 %.
--
-- Le taux le plus faible est observé en janvier 2022,
-- avec 2 725 tickets ayant dépassé le SLA sur 5 638 tickets.
--
-- Le taux le plus élevé est observé en novembre 2023,
-- avec 2 836 tickets ayant dépassé le SLA sur 5 443 tickets.

-- Interprétation :
-- Le taux de dépassement SLA reste globalement stable autour de 50 %
-- sur l'ensemble de la période analysée.
--
-- Aucune tendance forte à la hausse ou à la baisse n'est visible
-- dans les résultats mensuels.
--
-- Les prochaines analyses permettront de vérifier si certains canaux,
-- produits, catégories ou niveaux de priorité expliquent davantage
-- les dépassements SLA.


-- 3.3 TAUX MENSUEL D'ESCALADE

-- Calcul du nombre et du taux de tickets escaladés chaque mois.

SELECT 

created_month,
COUNT(*) AS total_tickets,
SUM(escalation_flag) AS escalated_tickets,

ROUND(
SUM(escalation_flag) * 100.0 / COUNT(*), 2
) AS escalation_rate_percent

FROM vw_support_ticket_analysis
GROUP BY created_month
ORDER BY created_month;

-- Résultat :
-- Le taux mensuel d'escalade varie entre 48,62 % et 52,34 %.
--
-- Le taux le plus faible est observé en mai 2023,
-- avec 2 760 tickets escaladés sur 5 677 tickets.
--
-- Le taux le plus élevé est observé en décembre 2024,
-- avec 3 009 tickets escaladés sur 5 749 tickets.

-- Interprétation :
-- Le taux d'escalade reste globalement stable autour de 50 %
-- sur l'ensemble de la période analysée.
--
-- Aucune tendance forte à la hausse ou à la baisse n'est visible
-- dans les résultats mensuels.
--
-- Les prochaines analyses permettront d'identifier si certains canaux,
-- catégories, produits ou niveaux de priorité sont davantage associés
-- aux escalades.


-- 3.4 DÉLAIS MOYENS ET SATISFACTION CLIENT PAR MOIS

-- Calcul des délais moyens de traitement et de la satisfaction moyenne pour chaque mois de création des tickets.

SELECT
created_month,
COUNT(*) AS total_tickets,

ROUND(
AVG(first_response_time_hours)::NUMERIC, 2) AS average_first_response_time_hours,

ROUND(
AVG(resolution_time_hours)::NUMERIC, 2) AS average_resolution_time_hours,

ROUND(
AVG(customer_satisfaction_score), 2) AS average_customer_satisfaction_score

FROM vw_support_ticket_analysis
GROUP BY created_month
ORDER BY created_month;

-- Résultat :
-- Le délai moyen de première réponse varie entre 35,91 heures
-- et 37,13 heures selon les mois.
--
-- Le délai moyen de résolution varie entre 119,17 heures
-- et 122,39 heures selon les mois.
--
-- La satisfaction client moyenne varie entre 2,95 sur 5
-- et 3,04 sur 5.
--
-- Le délai de première réponse le plus élevé est observé en septembre 2024,
-- avec 37,13 heures.
--
-- Le délai de résolution le plus élevé est observé en mai 2023,
-- avec 122,39 heures.
--
-- La satisfaction moyenne la plus faible est observée en septembre 2024,
-- avec une note de 2,95 sur 5.

-- Interprétation :
-- Les délais de première réponse, les délais de résolution et la satisfaction
-- restent globalement stables sur l'ensemble de la période analysée.
--
-- Aucune amélioration ou dégradation mensuelle marquée n'est visible
-- dans ces indicateurs.
--
-- Les analyses suivantes permettront de vérifier si certains produits,
-- catégories, canaux ou niveaux de priorité présentent des performances
-- différentes de la moyenne globale.


/* =============================================================================
   4. COMPARAISONS OPÉRATIONNELLES
   ============================================================================= */

-- 4.1 PERFORMANCE PAR CATÉGORIE DE TICKET

-- Comparaison des principaux indicateurs de performance selon la catégorie de ticket.

SELECT 
category,
COUNT(*) AS total_tickets,
SUM(sla_breached_flag) AS sla_breached_tickets,
SUM(escalation_flag) AS escalated_tickets,

ROUND(
AVG(first_response_time_hours)::NUMERIC, 2) AS average_first_response_time_hours,

ROUND(
AVG(resolution_time_hours)::NUMERIC, 2) AS average_resolution_time_hours,

ROUND(
AVG(customer_satisfaction_score), 2) AS average_customer_satisfaction_score,

ROUND(
SUM(sla_breached_flag)* 100.0 / COUNT(*), 2) AS sla_breach_rate_percent,

ROUND(
SUM(escalation_flag)* 100.0 / COUNT(*), 2) AS escalation_rate_percent

FROM vw_support_ticket_analysis
GROUP BY category
ORDER BY total_tickets DESC, category;

-- Résultat :
-- Les volumes de tickets sont très proches entre les catégories,
-- avec un minimum de 19 864 tickets pour Account Suspension
-- et un maximum de 20 169 tickets pour Feature Request.
--
-- Le taux de dépassement SLA varie entre 49,46 % pour
-- Subscription Cancellation et 50,76 % pour Performance Issue.
--
-- Le taux d'escalade varie entre 49,74 % pour Account Suspension
-- et 50,73 % pour Refund Request.
--
-- Les délais moyens de première réponse, de résolution et les notes
-- moyennes de satisfaction restent également très proches
-- entre les différentes catégories.

-- Interprétation :
-- Aucune catégorie ne présente un écart de performance majeur
-- par rapport aux autres catégories dans les données analysées.
--
-- Les indicateurs SLA, escalade, délais et satisfaction sont
-- globalement homogènes selon la catégorie de ticket.
--
-- Les prochaines comparaisons par canal, priorité, région et produit
-- permettront de vérifier si des écarts plus significatifs apparaissent
-- selon d'autres dimensions opérationnelles.


-- 4.2 PERFORMANCE PAR CANAL DE CONTACT

-- Comparaison des principaux indicateurs de performance selon le canal de contact utilisé par les clients.

SELECT 

channel,
COUNT(*) AS total_tickets,
SUM(sla_breached_flag) AS sla_breached_tickets,
SUM(escalation_flag) AS escalated_tickets,

ROUND(
AVG(first_response_time_hours)::NUMERIC, 2) AS average_first_response_time_hours,

ROUND(
AVG(resolution_time_hours)::NUMERIC, 2) AS  average_resolution_time_hours,

ROUND(
AVG(customer_satisfaction_score), 2) AS average_customer_satisfaction_score,

ROUND(
SUM(sla_breached_flag) * 100.0 / COUNT(*), 2) AS sla_breach_rate_percent,

ROUND(
SUM(escalation_flag) * 100.0 / COUNT(*), 2) AS escalation_rate_percent

FROM vw_support_ticket_analysis
GROUP BY channel
ORDER BY total_tickets DESC, channel;

-- Résultat :
-- Les volumes de tickets sont très proches entre les canaux de contact,
-- avec un minimum de 39 726 tickets pour Email
-- et un maximum de 40 090 tickets pour Web Form.
--
-- Le taux de dépassement SLA varie entre 49,84 % pour Web Form
-- et 50,14 % pour Email.
--
-- Le taux d'escalade varie entre 50,11 % pour Social Media
-- et 50,34 % pour Email.
--
-- Les délais moyens de première réponse et de résolution,
-- ainsi que la satisfaction moyenne, restent très proches
-- entre les différents canaux de contact.

-- Interprétation :
-- Aucun canal de contact ne présente un écart de performance majeur
-- par rapport aux autres canaux dans les données analysées.
--
-- Les indicateurs SLA, escalade, délais et satisfaction sont
-- globalement homogènes selon le canal utilisé.
--
-- Les prochaines analyses par priorité, région et produit permettront
-- de vérifier si des écarts plus importants apparaissent selon
-- d'autres dimensions opérationnelles.


-- 4.3 PERFORMANCE PAR NIVEAU DE PRIORITÉ

-- Comparaison des principaux indicateurs de performance selon le niveau de priorité des tickets.

SELECT 

priority,
COUNT(*) AS total_tickets,
SUM(sla_breached_flag) AS sla_breached_tickets,
SUM(escalation_flag) AS escalated_tickets,

ROUND(
AVG(first_response_time_hours)::NUMERIC, 2) AS average_first_response_time_hours,

ROUND(
AVG(resolution_time_hours)::NUMERIC, 2) AS  average_resolution_time_hours,

ROUND(
AVG(customer_satisfaction_score), 2) AS average_customer_satisfaction_score,

ROUND(
SUM(sla_breached_flag) * 100.0 / COUNT(*), 2) AS sla_breach_rate_percent,

ROUND(
SUM(escalation_flag) * 100.0 / COUNT(*), 2) AS escalation_rate_percent

FROM vw_support_ticket_analysis
GROUP BY priority
ORDER BY total_tickets DESC, priority;

-- Résultat :
-- Les volumes de tickets sont très proches entre les niveaux de priorité,
-- avec un minimum de 49 762 tickets pour Low
-- et un maximum de 50 241 tickets pour High.
--
-- Le taux de dépassement SLA varie entre 49,83 % pour Urgent
-- et 50,24 % pour Low.
--
-- Le taux d'escalade varie entre 49,91 % pour Low
-- et 50,49 % pour Medium.
--
-- Les délais moyens de première réponse, de résolution et la satisfaction
-- moyenne restent très proches entre les différents niveaux de priorité.

-- Interprétation :
-- Les performances observées sont globalement homogènes selon
-- le niveau de priorité des tickets.
--
-- Les tickets Urgent ne présentent pas de délai de réponse,
-- de délai de résolution ou de taux SLA nettement différent
-- des autres niveaux de priorité.
--
-- Aucun niveau de priorité ne présente un écart majeur permettant,
-- à lui seul, d'identifier une difficulté opérationnelle spécifique.
--
-- La comparaison par région et par produit permettra de rechercher
-- d'éventuelles différences selon d'autres dimensions opérationnelles.


-- 4.4 PERFORMANCE PAR RÉGION

-- Comparaison des principaux indicateurs de performance selon la région des tickets.

SELECT 

region,
COUNT(*) AS total_tickets,
SUM(sla_breached_flag) AS sla_breached_tickets,
SUM(escalation_flag) AS escalated_tickets,

ROUND(
AVG(first_response_time_hours)::NUMERIC, 2) AS average_first_response_time_hours,

ROUND(
AVG(resolution_time_hours)::NUMERIC, 2) AS  average_resolution_time_hours,

ROUND(
AVG(customer_satisfaction_score), 2) AS average_customer_satisfaction_score,

ROUND(
SUM(sla_breached_flag) * 100.0 / COUNT(*), 2) AS sla_breach_rate_percent,

ROUND(
SUM(escalation_flag) * 100.0 / COUNT(*), 2) AS escalation_rate_percent

FROM vw_support_ticket_analysis
GROUP BY region
ORDER BY total_tickets DESC, region;

-- Résultat :
-- Les volumes de tickets sont proches entre les régions,
-- avec un minimum de 33 047 tickets pour Australia
-- et un maximum de 33 576 tickets pour Africa.
--
-- Le taux de dépassement SLA varie entre 49,66 % pour Asia
-- et 50,20 % pour Africa.
--
-- Le taux d'escalade varie entre 49,98 % pour Africa et Europe
-- et 50,51 % pour Australia.
--
-- Les délais moyens de première réponse, de résolution et la satisfaction
-- moyenne restent très proches entre les régions.

-- Interprétation :
-- Aucun écart de performance majeur n'apparaît entre les régions
-- dans les données analysées.
--
-- Les KPI de SLA, d'escalade, de délais et de satisfaction sont
-- globalement homogènes selon la région.
--
-- La prochaine analyse portera sur les produits afin de vérifier
-- si cette dimension fait davantage apparaître des différences
-- opérationnelles.


/* =============================================================================
   5. SYNTHÈSE DES KPI
   ============================================================================= */

-- La vue analytique contient 200 000 tickets.
--
-- Les KPI globaux observés sont les suivants :
-- - taux de dépassement SLA : 50,02 % ;
-- - taux d'escalade : 50,21 % ;
-- - délai moyen de première réponse : 36,31 heures ;
-- - délai moyen de résolution : 120,54 heures ;
-- - satisfaction client moyenne : 3,00 sur 5.
--
-- Les KPI mensuels restent globalement stables sur la période analysée :
-- - volume mensuel : entre 5 017 et 5 820 tickets ;
-- - taux de dépassement SLA : entre 48,33 % et 52,10 % ;
-- - taux d'escalade : entre 48,62 % et 52,34 % ;
-- - délai moyen de première réponse : entre 35,91 et 37,13 heures ;
-- - délai moyen de résolution : entre 119,17 et 122,39 heures ;
-- - satisfaction moyenne : entre 2,95 et 3,04 sur 5.
--
-- Les analyses par catégorie, canal, priorité et région ne font pas
-- apparaître d'écart de performance majeur.
--
-- Les indicateurs restent globalement homogènes selon les dimensions
-- opérationnelles analysées.
--
-- Le fichier suivant, 05_business_insights.sql, présentera les constats
-- métier, les limites de l'analyse et les recommandations associées.