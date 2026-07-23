/* =============================================================================
   PROJET : IT Support Tickets Analysis
   FICHIER : 05_business_insights.sql
   BASE DE DONNÉES : it_support_tickets_db
   SOURCE ANALYTIQUE : vw_support_ticket_analysis

   OBJECTIF :
   Relier les KPI entre eux afin d'identifier des constats métier,
   d'exposer les limites de l'analyse et de formuler des recommandations
   fondées sur les données.
   ============================================================================= */

/* =============================================================================
   1. OBJECTIF ET DÉMARCHE D'ANALYSE
   ============================================================================= */

-- Ce fichier complète les KPI calculés dans 04_kpi_analysis.sql.
--
-- Les analyses précédentes ont permis de mesurer :
-- - le volume de tickets ;
-- - le taux de dépassement SLA ;
-- - le taux d'escalade ;
-- - les délais moyens de première réponse et de résolution ;
-- - la satisfaction client moyenne.
--
-- L'objectif est désormais d'étudier les relations entre ces indicateurs,
-- notamment entre le respect du SLA, les escalades, les délais de traitement
-- et la satisfaction client.
--
-- Les résultats seront interprétés avec prudence :
-- - aucun objectif SLA officiel n'est disponible ;
-- - aucun seuil de satisfaction cible n'est fourni ;
-- - le dataset est synthétique.
--
-- Les requêtes de ce fichier utilisent la vue
-- vw_support_ticket_analysis.


/* =============================================================================
   2. RELATION ENTRE DÉPASSEMENT SLA ET ESCALADE
   ============================================================================= */

-- 2.1 RÉPARTITION DES TICKETS DANS ET HORS SLA

-- Répartition des tickets selon le respect ou non du SLA.

SELECT 
CASE 
	WHEN sla_breached_flag = 1 THEN 'SLA BREACHED' ELSE 'SLA RESPECTED'
END AS sla_status,

 COUNT(*) AS total_tickets,
 
 -- Calcul du pourcentage de chaque groupe parmi tous les tickets.
ROUND(
COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2
) AS ticket_rate_percent
 
 
 FROM vw_support_ticket_analysis
 GROUP BY sla_breached_flag
 ORDER BY sla_breached_flag;
 
 -- Résultat :
-- Sur un total de 200 000 tickets :
-- - 99 957 tickets respectent le SLA, soit 49,98 % ;
-- - 100 043 tickets dépassent le SLA, soit 50,02 %.
--
-- La répartition entre les tickets dans le SLA et hors SLA
-- est quasiment équilibrée.

-- Interprétation :
-- Environ un ticket sur deux dépasse le SLA dans les données analysées.
--
-- Cette répartition servira de base à la prochaine analyse :
-- comparer le taux d'escalade des tickets dans le SLA
-- avec celui des tickets hors SLA.
 


-- 2.2 TAUX D'ESCALADE SELON LE RESPECT DU SLA

-- Comparaison du taux d'escalade entre les tickets dans le SLA et les tickets hors SLA.
 
SELECT 
  CASE 
  	WHEN sla_breached_flag = 1 THEN 'SLA BREACHED' ELSE 'SLA RESPECTED'
  END AS breached_status,
  
  COUNT(*) AS total_tickets,
  
  SUM(escalation_flag) AS escalated_tickets,
  
  ROUND(
  SUM(escalation_flag) * 100.0 / COUNT(*), 2
  ) AS escalation_rate_percent
  
 FROM vw_support_ticket_analysis
 
 GROUP BY sla_breached_flag
 ORDER BY sla_breached_flag;
 
 -- Résultat :
-- Parmi les 99 957 tickets respectant le SLA,
-- 50 317 ont été escaladés, soit 50,34 %.
--
-- Parmi les 100 043 tickets ayant dépassé le SLA,
-- 50 104 ont été escaladés, soit 50,08 %.
--
-- Le taux d'escalade est légèrement plus faible pour les tickets hors SLA,
-- avec un écart de 0,26 point de pourcentage.

-- Interprétation :
-- Les tickets hors SLA ne présentent pas un taux d'escalade plus élevé
-- que les tickets respectant le SLA.
--
-- L'écart observé entre les deux groupes est très faible.
-- Dans les données analysées, le dépassement du SLA ne semble donc pas
-- être associé à une hausse notable des escalades.
--
-- Cette analyse décrit une association observée dans les données.
-- Elle ne permet pas d'établir une relation de cause à effet.
  
 
/* =============================================================================
   3. IMPACT OPÉRATIONNEL DES ESCALADES
   ============================================================================= */


-- Comparaison des délais de traitement et de la satisfaction entre les tickets escaladés et non escaladés.

SELECT 

CASE 
	WHEN escalation_flag = 1 THEN 'ESCALATED TICKET' ELSE 'NOT ESCALATED TICKET'
END AS escalation_status,

COUNT(*) AS total_tickets,

ROUND(
AVG(first_response_time_hours)::NUMERIC, 2) AS average_first_response_time_hours,

ROUND(
AVG(resolution_time_hours)::NUMERIC, 2) AS average_resolution_time_hours,

ROUND(
AVG(customer_satisfaction_score), 2) AS average_customer_satisfaction_score

FROM vw_support_ticket_analysis
GROUP BY escalation_flag
ORDER BY escalation_flag;

-- Résultat :
-- Les tickets non escaladés représentent 99 579 tickets.
-- Les tickets escaladés représentent 100 421 tickets.
--
-- Le délai moyen de première réponse est de 36,33 heures
-- pour les tickets non escaladés et de 36,29 heures
-- pour les tickets escaladés.
--
-- Le délai moyen de résolution est de 120,60 heures
-- pour les tickets non escaladés et de 120,48 heures
-- pour les tickets escaladés.
--
-- La satisfaction moyenne est de 3,00 sur 5 pour les deux groupes.

-- Interprétation :
-- Les tickets escaladés et non escaladés présentent des délais moyens
-- de première réponse et de résolution quasiment identiques.
--
-- Les écarts observés sont très faibles et ne font pas apparaître
-- de différence opérationnelle notable entre les deux groupes.
--
-- La satisfaction client moyenne est également identique après arrondi.
--
-- Dans les données analysées, l'escalade ne semble donc pas associée
-- à une variation notable des délais ou de la satisfaction client.
--
-- Cette analyse décrit une association observée dans les données.
-- Elle ne permet pas d'établir une relation de cause à effet.


/* =============================================================================
   4. IMPACT OPÉRATIONNEL DES DÉPASSEMENTS SLA
   ============================================================================= */

-- Comparaison des délais de traitement et de la satisfaction entre les tickets respectant le SLA et les tickets hors SLA.

SELECT 

CASE 
	WHEN sla_breached_flag = 1 THEN 'SLA BREACHED' ELSE 'SLA RESPECTED'
END AS sla_status,

COUNT(*) AS total_tickets,

ROUND(
AVG(first_response_time_hours)::NUMERIC, 2) AS average_first_response_time_hours,

ROUND(
AVG(resolution_time_hours)::NUMERIC, 2) AS average_resolution_time_hours,

ROUND(
AVG(customer_satisfaction_score), 2) AS average_customer_satisfaction_score

FROM vw_support_ticket_analysis
GROUP BY sla_breached_flag
ORDER BY sla_breached_flag;

-- Résultat :
-- Les tickets respectant le SLA représentent 99 957 tickets.
-- Les tickets ayant dépassé le SLA représentent 100 043 tickets.
--
-- Le délai moyen de première réponse est de 36,38 heures
-- pour les tickets respectant le SLA et de 36,24 heures
-- pour les tickets hors SLA.
--
-- Le délai moyen de résolution est de 120,63 heures
-- pour les tickets respectant le SLA et de 120,45 heures
-- pour les tickets hors SLA.
--
-- La satisfaction moyenne est de 3,00 sur 5 pour les deux groupes.

-- Interprétation :
-- Les tickets respectant le SLA et les tickets hors SLA présentent
-- des délais moyens de première réponse et de résolution très proches.
--
-- Les écarts observés sont faibles et ne font pas apparaître
-- de différence opérationnelle notable entre les deux groupes.
--
-- La satisfaction client moyenne est identique après arrondi.
--
-- Dans les données analysées, le dépassement du SLA ne semble donc pas
-- associé à une variation notable des délais ou de la satisfaction client.
--
-- Cette analyse décrit une association observée dans les données.
-- Elle ne permet pas d'établir une relation de cause à effet.


/* =============================================================================
   5. SYNTHÈSE DES CONSTATS MÉTIER
   ============================================================================= */

-- 5.1 PRINCIPAUX RÉSULTATS OBSERVÉS
-- Les analyses réalisées mettent en évidence les constats suivants :
--
-- - La répartition entre les tickets respectant le SLA et les tickets
--   hors SLA est quasiment équilibrée :
--   49,98 % des tickets respectent le SLA et 50,02 % le dépassent.
--
-- - Le taux d'escalade est quasiment identique selon le respect du SLA :
--   50,34 % pour les tickets respectant le SLA et
--   50,08 % pour les tickets hors SLA.
--
-- - Les tickets escaladés et non escaladés présentent des délais moyens
--   de première réponse et de résolution très proches.
--
-- - Les tickets respectant le SLA et les tickets hors SLA présentent
--   également des délais moyens et une satisfaction moyenne très proches.
--
-- - Les comparaisons par catégorie, canal, priorité et région n'ont pas
--   fait apparaître d'écart de performance majeur.
--
-- - Les KPI mensuels restent globalement stables sur la période analysée.
--
-- Les résultats observés ne mettent donc pas en évidence de segment,
-- de période ou de relation opérationnelle présentant une différence
-- notable dans les dimensions analysées.



-- 5.2 CONCLUSIONS RÉELLEMENT POSSIBLES

-- Les données permettent de conclure que les indicateurs analysés
-- sont globalement homogènes dans le périmètre étudié.
--
-- Aucun écart majeur n'apparaît :
-- - entre les tickets respectant le SLA et les tickets hors SLA ;
-- - entre les tickets escaladés et non escaladés ;
-- - entre les catégories, canaux, priorités et régions ;
-- - entre les différentes périodes mensuelles.
--
-- Les résultats ne permettent pas d'identifier un segment opérationnel
-- présentant une performance nettement différente des autres.
--
-- Les données ne permettent toutefois pas d'établir une relation
-- de cause à effet.
--
-- Par exemple, les résultats ne permettent pas d'affirmer que :
-- - le dépassement du SLA provoque une escalade ;
-- - une escalade dégrade la satisfaction client ;
-- - une catégorie, un canal ou une région explique à lui seul
--   les délais observés.
--
-- Les analyses réalisées décrivent uniquement les associations observées
-- dans le dataset.


/* =============================================================================
   6. LIMITES DE L'ANALYSE
   ============================================================================= */


-- 6.1 ABSENCE DE CIBLE SLA OFFICIELLE

-- Le dataset indique si un ticket a dépassé le SLA,
-- mais il ne fournit pas les objectifs de délai associés.
--
-- Il n'est donc pas possible de déterminer :
-- - le délai SLA attendu pour chaque type de ticket ;
-- - si les objectifs diffèrent selon la priorité, le canal ou la région ;
-- - le niveau de dépassement acceptable pour l'organisation.
--
-- Le taux de dépassement SLA observé permet de décrire la situation,
-- mais ne permet pas, à lui seul, de qualifier la performance
-- comme satisfaisante ou insuffisante.



-- 6.2 ABSENCE DE SEUIL DE SATISFACTION CIBLE

-- Le dataset fournit une note de satisfaction client comprise entre 1 et 5,
-- mais il ne précise pas le niveau de satisfaction attendu par l'organisation.
--
-- Il n'est donc pas possible de déterminer :
-- - si une note moyenne de 3,00 sur 5 est considérée comme satisfaisante ;
-- - quel seuil doit déclencher une action d'amélioration ;
-- - si les attentes de satisfaction diffèrent selon le type de ticket
--   ou le profil de client.
--
-- La satisfaction moyenne permet de comparer les groupes entre eux,
-- mais elle ne permet pas, à elle seule, d'évaluer la qualité du support
-- par rapport à un objectif métier officiel.



-- 6.3 JEU DE DONNÉES SYNTHÉTIQUE ET VARIABLES MÉTIER MANQUANTES

-- Le dataset utilisé est synthétique.
--
-- Les résultats permettent de démontrer une démarche d'analyse,
-- de calcul de KPI et de visualisation Power BI.
--
-- Ils ne permettent toutefois pas de généraliser les conclusions
-- à un service support réel sans validation sur des données opérationnelles.
--
-- Certaines variables métier importantes ne sont pas disponibles,
-- notamment :
-- - l'équipe ou l'agent en charge du ticket ;
-- - les horaires de prise en charge et la disponibilité des équipes ;
-- - le nombre de réouvertures d'un ticket ;
-- - la cause détaillée de l'incident ;
-- - le niveau de compétence requis ;
-- - les engagements SLA précis selon le contrat ou la priorité ;
-- - les actions réalisées pendant le traitement.
--
-- L'absence de ces variables limite l'identification des facteurs
-- pouvant expliquer les délais, les escalades ou la satisfaction client.


/* =============================================================================
   7. RECOMMANDATIONS
   ============================================================================= */

-- 7.1 ACTIONS DE SUIVI JUSTIFIÉES PAR LES RÉSULTATS

-- Les analyses ne mettent pas en évidence de segment présentant
-- une performance nettement différente selon la catégorie, le canal,
-- la priorité ou la région.
--
-- Il n'est donc pas justifié, sur la seule base de ce dataset,
-- de recommander une action corrective ciblée sur une dimension précise.
--
-- Les recommandations prioritaires sont les suivantes :
--
-- - définir des objectifs SLA officiels, selon les engagements de service ;
-- - définir un seuil de satisfaction client cible ;
-- - suivre régulièrement les KPI dans un dashboard Power BI ;
-- - mettre en place des alertes lorsqu'un KPI s'écarte durablement
--   de la cible définie ;
-- - approfondir l'analyse lorsqu'un écart apparaît selon une période,
--   une catégorie, un canal, une priorité ou une région.
--
-- Cette démarche permettrait de passer d'une analyse descriptive
-- à un pilotage opérationnel fondé sur des objectifs mesurables.


-- 7.2 DONNÉES COMPLÉMENTAIRES À COLLECTER

-- Afin d'approfondir l'analyse et d'identifier les causes possibles
-- des délais, des escalades et de la satisfaction client, il serait utile
-- de collecter des données complémentaires.
--
-- Les données recommandées sont notamment :
--
-- - l'équipe ou l'agent responsable du ticket ;
-- - les horaires de création, de première réponse et de résolution ;
-- - les plages de disponibilité des équipes support ;
-- - le nombre de réouvertures du ticket ;
-- - le nombre de relances effectuées par le client ;
-- - la cause détaillée de l'incident ;
-- - le type d'action réalisée pour résoudre le ticket ;
-- - le niveau de compétence ou de support requis ;
-- - les engagements SLA applicables selon le contrat client ;
-- - le niveau de criticité métier réel du ticket ;
-- - le statut de résolution au premier contact ;
-- - le motif donné par le client pour sa note de satisfaction.
--
-- Ces données permettraient d'aller au-delà des constats descriptifs
-- et d'identifier plus précisément les facteurs associés aux délais,
-- aux escalades et à la satisfaction client.


-- 7.3 KPI À SUIVRE DANS POWER BI

-- Le dashboard Power BI devra permettre le suivi régulier
-- des principaux indicateurs du support client.
--
-- Les KPI prioritaires à afficher sont :
--
-- - le volume total de tickets ;
-- - le volume mensuel de tickets ;
-- - le taux de dépassement SLA ;
-- - le taux d'escalade ;
-- - le délai moyen de première réponse ;
-- - le délai moyen de résolution ;
-- - la satisfaction client moyenne.
--
-- Ces KPI devront pouvoir être analysés selon :
-- - la période ;
-- - la catégorie ;
-- - le canal de contact ;
-- - le niveau de priorité ;
-- - la région ;
-- - le produit ;
-- - le segment client ;
-- - le type d'abonnement.
--
-- Le dashboard devra notamment permettre :
-- - de suivre l'évolution mensuelle des KPI ;
-- - de comparer les performances entre les différentes dimensions ;
-- - d'identifier rapidement les écarts par rapport aux cibles métier ;
-- - de filtrer les résultats selon les besoins des équipes support.
--
-- Les objectifs SLA et les seuils de satisfaction devront être intégrés
-- au dashboard lorsqu'ils seront définis par l'organisation.