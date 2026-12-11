# Contexte du projet

Tout ce qu'il faut savoir sur le projet en un seul endroit : le sujet, les dates, ce qui est attendu, nos choix et comment on travaille. L'avancement est dans le [projet GitHub](https://github.com/orgs/Farouk-Le-Clebar/projects/2) ; ce qui a été fait, et pourquoi, est dans le [journal de soutenance](journal.md).

## En bref

- **Module** : Epitech G-CLO-900 « Cloud Native: DevOps, IaC & Serverless », 2026-2027, Paris. Responsable : Jeremie Jaouen (GitHub @Kloox, jeremie@jjaouen.com).
- **Groupe « Clouding »** : Julien Dufaur (@Lopotiron), Louis Huguet (@Xer0ce), Ilhan Neuville (@IlhanTech).
- **Sujet complet** : [Google Doc du module](https://docs.google.com/document/d/1Tjl24_CwFHl3e4CMm0QVWkvEHeu2o5ur5St1jCW1S1k/edit) : syllabus, sujet et supports C00 à C08. Ces documents forment ensemble la spécification.
- **Ce qu'on construit** :
  - une **fondation** entièrement en Infrastructure as Code : réseau, IAM, cluster Kubernetes managé qui n'héberge **que** nos runners GitHub Actions, avec un autoscaling par ajout de nœuds ;
  - une **application 100 % serverless** : une toile de pixels collaborative façon r/place, d'au moins 10000×10000, pilotée par un bot Discord et un site web en temps réel ;
  - le tout déployé par Terraform et Helm via GitHub Actions (connexion à AWS sans clé, par OIDC), supervisé (métriques, logs, traces, alertes), et défendu en direct sur la prd.

## Calendrier

| Date | Quoi |
|---|---|
| 10 et 11/12/2026 | Day01 et Day02 (présentiel) |
| 13/12/2026 23:42 | Clôture des inscriptions au projet |
| 08/01/2027 | Day03 (visio) |
| **16/01/2027 09:30** | **Mid-term** |
| 22/01/2027 | Day04 (visio) |
| **05/02/2027 23:42** | **Fin du projet** |
| **06 → 13/02/2027** | **Soutenance** sur Teams, créneau à prendre sur l'intranet |

Toutes les activités sont obligatoires. Validation du module : assiduité, participation, réussite des évaluations et du projet.

## Notation et conditions éliminatoires

- Note : FAILED, puis de D à A.
  - **D** : le minimum en entreprise : app fonctionnelle, serverless et événementielle, déployée en IaC par une CI/CD qui marche, sécurité essentielle, schéma conforme, équipe capable d'expliquer.
  - **C, B, A** : de plus en plus de complétude, de justesse, de sécurité, d'observabilité, de montée en charge prouvée et de qualité de soutenance.
- **Éliminatoire** : pas de schéma d'architecture, pas d'application démontrable, ou une équipe incapable d'expliquer son infrastructure et son code.
- Tout est évalué sur la prd en ligne, le dépôt et l'oral.
- L'IA est autorisée pour construire. **Elle est interdite pendant la soutenance** (triche). Une partie que l'on ne sait pas expliquer compte comme non faite.

## Ce qui est attendu

### Prérequis (C01)

- Groupe de 3 verrouillé sur l'intranet.
- Dépôt GitHub privé, hors organisation Epitech ; membres et @Kloox ont accès.
- Commits **et tags** signés (GPG ou SSH), tous « Verified ».
- Deux environnements isolés **dev** et **prd** ; le prof a accès aux deux (ressources et facturation).
- Alertes de budget dès le premier jour.

### Fondation (C02, C04)

- Terraform avec état distant dans S3 ; Helm pour les runners.
- Réseau : VPC, sous-réseaux, NAT, routage.
- IAM au moindre privilège. **Accès humains dans une pile séparée** : détruire la fondation ou l'app ne retire l'accès à personne.
- Cluster EKS avec un groupe de nœuds réservé aux runners.
- Runners GitHub Actions auto-hébergés, déployés par Helm, qui s'enregistrent dynamiquement et **montent en charge par ajout de nœuds**. Autorisé : runners en prd seulement.
- Reproductible (`apply`) et jetable (`destroy`) : après un destroy, plus rien de facturable sauf la pile d'accès.
- Garde-fous de coût : petites machines, nombre maximal de nœuds, budgets.

### GitFlow et CI/CD (C03)

- `main` protégée, branches `feature/*` courtes, PR relues, releases par tags semver (`v1.2.0`).
- Sur PR : `terraform fmt -check`, `validate`, `plan` dev **et** prd.
- Sur tag : apply dev puis prd, avec les environnements GitHub Actions.
- Workflows manuels de destroy pour dev et prd.
- Connexion GitHub → AWS par OIDC, limitée au dépôt et à l'environnement. Aucune clé AWS longue durée dans GitHub.
- Jobs sur nos runners quand ils existent, avec une bascule sans modifier les workflows.

### Application serverless (C05, C06, C07)

Contraintes obligatoires :

- 100 % serverless : ni VM, ni charge Kubernetes pour l'app.
- Toute entrée publique passe par **API Gateway** ; aucune fonction appelable directement depuis Internet.
- Événementiel et asynchrone : un proxy vérifie, acquitte vite et publie ; un worker fait le travail.
- Une fonction = une responsabilité = un rôle IAM dédié.
- Stockage serverless uniquement : DynamoDB et S3, pas de SQL.
- Secrets dans Secrets Manager, HTTPS partout.
- Files d'échec (DLQ), consommateurs **idempotents** (un message peut arriver deux fois).

Bot Discord : interactions HTTP uniquement (discord.js ou discord.py en process permanent : hors sujet). Le proxy vérifie la signature **Ed25519** avant tout, répond au PING et renvoie une réponse différée.

| Commande | Paramètres | Effet | Droit |
|---|---|---|---|
| `/draw` | x, y, color | Pose un pixel ; quota par utilisateur ; refusé pendant une pause | tous |
| `/get` | — | Renvoie la toile en PNG ou JPEG | tous |
| `/snapshot` | — | Image horodatée dans un bucket privé, renvoie une URL pré-signée | admin selon C07, tous selon le sujet : à clarifier |
| `/admin pause` / `/admin resume` | — | Bloque ou débloque tous les dessins (Discord et web) | admin |
| `/admin clear` | — | Efface toute la toile | admin |
| `/admin ratelimit` | user, limit (par minute) | Quota spécifique pour un utilisateur | admin |

Données : grille d'au moins 10000×10000, découpée en tuiles ; pour chaque pixel, couleur, auteur et date ; quota par défaut proposé de 20 pixels par minute ; cohérence en cas d'écritures simultanées.

Site web :
- hébergement serverless ;
- connexion Discord OAuth2 avec le seul droit `identify`, sans stocker le jeton Discord ;
- **temps réel sans polling ni bouton rafraîchir** ;
- rapide sur toute la grille : seule la zone visible est dessinée, avec zoom, déplacement et tuiles ;
- clic sur un pixel : auteur et date ;
- **pinceau** de taille réglable qui passe par la même chaîne gateway → proxy → file.

### Supervision (C08)

- Cluster : CPU, RAM, nombre de nœuds et de pods, activité des runners.
- App : invocations, erreurs, latence, profondeur et âge des files, DLQ.
- Logs JSON cherchables ; une requête suivie de bout en bout par un `correlation_id`.
- Au moins une alerte sur une ressource et une alerte applicative, envoyées sur un vrai canal.
- Montée en charge **prouvée sur les dashboards** pendant la soutenance (runners et app).

### Soutenance (sujet §5)

- Chaque membre : micro, webcam si possible, connexion stable, partage d'écran depuis sa machine.
- À montrer :
  - le chemin IDE → PR → revue → tag → prd ;
  - les runners actifs ;
  - l'app en temps réel sur la grande grille ;
  - la montée en charge ;
  - la sécurité : moindre privilège, rien de public, secrets, HTTPS, OIDC, signature Discord ;
  - la supervision, les traces et au moins une alerte utile.
- Le **schéma d'architecture** doit être spécifique à AWS et correspondre à la réalité. **Chacun doit savoir l'expliquer.**
- Open source autorisé si on sait le justifier et l'expliquer, et s'il est maintenu et sûr.

## Nos choix

| Sujet | Choix | Détail |
|---|---|---|
| Fournisseur | AWS | Deux comptes isolés, dev et prd, créés par deux personnes différentes : les crédits gratuits ne valent qu'un compte par personne |
| Région | Paris, `eu-west-3` | Proximité des utilisateurs, données dans l'UE |
| Accès humains | Pile `infra/access` | Groupe `clouding-admins`, un utilisateur IAM par membre, jamais détruite avec le reste |
| Connexion locale | `aws login` | Identifiants temporaires, aucune clé d'accès longue durée |
| Entrée Discord | API Gateway REST | `POST /discord` (Discord n'appelle qu'en HTTP), X-Ray possible |
| Site web | API Gateway WebSocket | Tout le site : tuiles, abonnements, inspection, dessins, réception des pixels |
| Connexion du site | `POST /auth/discord` (REST) | Échange du code OAuth2 contre un jeton de session vérifié à l'ouverture du WebSocket |
| Files | SQS + DLQ | `discord-commands`, `pixel-draw`, `snapshot-requested` |
| Données | DynamoDB | Table `pixels` : un item par pixel (`TILE#tx#ty` / `PX#x#y`, tuiles de 64×64) avec Streams ; table `state` : pause, quotas |
| Temps réel | DynamoDB Streams → Lambda → WebSocket | Seuls les pixels modifiés sont poussés aux navigateurs abonnés à la tuile |
| Snapshots | S3 privé + URL pré-signée | Événement S3 → notifier → Discord |
| Runners | EKS en prd + ARC | Cluster Autoscaler ; fondation prd détruite quand personne ne travaille |

Le détail de chaque décision, avec les questions probables du jury, est dans le [journal](journal.md).

### Risques connus

- **Coût** : le plan de contrôle EKS coûte environ 0,10 $/h et une NAT Gateway environ 0,045 $/h. Allumés en continu, ils vident les crédits du compte prd en moins de deux mois.
- **Plan Free AWS** : le compte se ferme quand ses crédits sont épuisés. Ne jamais rejoindre AWS Organizations : le compte passe alors au plan payant et perd ses crédits.
- **EKS** : un groupe de nœuds ne s'agrandit pas seul ; il faut Cluster Autoscaler.
- **API Gateway** : X-Ray seulement sur la REST API (ni HTTP API, ni WebSocket). Un message WebSocket fait 128 Ko maximum ; une connexion est coupée après 10 minutes d'inactivité ou 2 heures.
- **DynamoDB** : 400 Ko maximum par item, d'où un item par pixel.
- **GitHub** : l'organisation `Farouk-Le-Clebar` est au plan gratuit. Sur un dépôt privé, ni protection de branche ni environnements (issue #12). Les relecteurs obligatoires d'environnement exigent GitHub Enterprise.

## Comptes et accès

- **AWS dev** : compte `206919231379`, connexion https://clouding-cloudnative-dev.signin.aws.amazon.com/console.
- **AWS prd** : compte `306618892472`, connexion https://clouding-cloudnative-prd.signin.aws.amazon.com/console.
- **État Terraform** : bucket `clouding-<env>-tfstate-<ID du compte>`, une clé par pile (`access/`, `foundation/`, …).
- **Profils CLI** : `clouding-dev` et `clouding-prd`, ouverts par `aws login --profile <profil>`.
- **Prof** : @Kloox a accès au dépôt. Son accès AWS (lecture seule, mot de passe chiffré avec sa clé PGP d'empreinte `7945 8AF8 9147 89FF 0B1F E206 6112 D9BA 2A84 BE7B`) est prévu dans l'issue #35.
- **Secrets** : jamais dans le dépôt, ni dans l'état commité, ni dans une PR. Mots de passe initiaux transmis en message privé.

## Comment on travaille

- **Une tâche = une issue = une branche `feature/<numéro>-<sujet>` = une PR** avec `Closes #<numéro>`. Toutes les tâches sont dans le [projet GitHub](https://github.com/orgs/Farouk-Le-Clebar/projects/2), relié au dépôt (onglet Projects).
- **Responsables** :
  - partie 1, fondation et DevOps : **Julien** ;
  - partie 2, backend serverless : **Louis** ;
  - partie 3, site web, temps réel et supervision de l'app : **Ilhan** ;
  - commun : les trois.
- **Relecture croisée** : Julien relit Louis, Louis relit Ilhan, Ilhan relit Julien.
- **Avant de fusionner** : commits signés, schéma mis à jour si l'architecture change, entrée ajoutée dans le [journal](journal.md).
- **Jalons** : prérequis 13/12, socle et pipelines 22/12, fondation 08/01, mid-term 16/01, application 22/01, supervision 29/01, rendu 05/02, soutenance 13/02.

## Pièges relevés par le prof (soutenances passées)

- Polling ou bouton rafraîchir au lieu du temps réel.
- Fonctions ou buckets publics ; bucket utilisé comme base de données.
- Écritures directes du client sans passer par la gateway et la file.
- Toute la grille dans un seul document.
- Contrôle admin absent dans le worker.
- Secrets en dur ; comptes de service par défaut trop puissants.
- Schéma qui ne correspond pas à l'implémentation.
- Traces, dashboards et alertes manquants.

## Liens

- Intranet : [module G-CLO-900](https://my.epitech.eu/units/2026/G-CLO-900/PAR-2), [projet Cloud & Serverless](https://my.epitech.eu/units/2026/G-CLO-900/PAR-2/projects/5667).
- Sujet : [Google Doc](https://docs.google.com/document/d/1Tjl24_CwFHl3e4CMm0QVWkvEHeu2o5ur5St1jCW1S1k/edit).
- Projet GitHub : https://github.com/orgs/Farouk-Le-Clebar/projects/2.
- Dans ce dossier : [journal de soutenance](journal.md), [schéma d'architecture](architecture.md).
