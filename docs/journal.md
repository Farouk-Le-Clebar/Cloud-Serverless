# Journal de soutenance

Une entrée par tâche terminée, dans l'ordre chronologique. Sert à expliquer à la soutenance ce qui a été fait, pourquoi, et comment le prouver. Aucun secret ici : seulement où il est rangé.

## Modèle d'entrée

```markdown
### NN. Titre (JJ/MM, qui)

- **Quoi** : le résultat concret.
- **Pourquoi** : l'exigence du sujet ou la raison du choix.
- **Comment** : fichiers et commandes.
- **Vérifié** : la preuve observée.
- **Limites** : ce qui reste imparfait ou à faire.
- **Questions possibles** : question du jury → réponse courte.
```

## Entrées

### 01. Lecture du sujet et cadrage (10/12, Ilhan)

- **Quoi** : lecture du syllabus, du sujet et des supports C00 à C08 ; relevé de l'intranet (dates, groupe, activités obligatoires).
- **Pourquoi** : le sujet demande de tout lire avant de commencer ; les supports C00 à C08 font partie de la spécification.
- **Comment** : synthèse dans `CONTEXTE.md` et copie brute du sujet dans `sujet-complet.txt` (hors dépôt, dossier de travail d'Ilhan).
- **Vérifié** : dates relevées sur l'intranet : fin du projet le 05/02/2027 23:42, mid-term le 16/01/2027, soutenance du 06 au 13/02/2027.
- **Limites** : verrouillage du groupe sur l'intranet non vérifié.
- **Questions possibles** : « Qu'est-ce qui rend un projet éliminatoire ? » → pas de schéma d'architecture, pas d'app démontrable en prd, ou une équipe incapable d'expliquer son travail.

### 02. Choix du fournisseur : AWS (10/12, équipe)

- **Quoi** : tout le projet tourne sur AWS, avec deux comptes isolés : dev et prd.
- **Pourquoi** : décision d'équipe. Raison principale à formuler par l'équipe avant la soutenance.
- **Comment** : services retenus : Lambda, API Gateway (REST pour l'entrée HTTP, WebSocket pour le temps réel), SQS, SNS, DynamoDB, S3, CloudFront, Secrets Manager, CloudWatch, X-Ray, EKS pour les runners.
- **Vérifié** : tous ces services sont disponibles sur le plan Free (liste officielle « Supported AWS services for Sign up for AWS (new) »).
- **Limites** : risques connus : les crédits gratuits ne valent que pour un compte par personne ; un compte au plan Free ferme quand ses crédits sont épuisés ; rejoindre AWS Organizations fait passer au plan payant ; EKS coûte environ 0,10 $/h et une NAT Gateway environ 0,045 $/h.
- **Questions possibles** : « Pourquoi une REST API plutôt qu'une HTTP API ? » → la REST API gère les traces X-Ray, nécessaires pour suivre une requête de bout en bout.

### 03. Répartition du travail en trois parties (10/12, équipe)

- **Quoi** : partie 1 fondation et DevOps, partie 2 backend serverless, partie 3 site web, temps réel et supervision de l'app ; contrats communs à fixer ensemble.
- **Pourquoi** : avancer en parallèle sans se bloquer ; chaque partie représente environ 7 jours de travail.
- **Comment** : `REPARTITION.md` (format des messages SQS, routes, clés DynamoDB, format des logs, nommage).
- **Vérifié** : chaque tâche du sujet est rattachée à une partie.
- **Limites** : noms à mettre sur chaque partie.
- **Questions possibles** : « Comment chacun connaît-il tout le système ? » → relecture croisée des PR (1 relit 2, 2 relit 3, 3 relit 1) et répétition où chacun présente la partie d'un autre.

### 04. Constat sur l'organisation GitHub (10/12, Ilhan)

- **Quoi** : le dépôt `Farouk-Le-Clebar/Cloud-Serverless` appartient à une organisation GitHub, pas à un compte personnel.
- **Pourquoi** : sur un dépôt privé, le plan gratuit d'organisation n'offre ni protection de branche ni environnements GitHub Actions, que le sujet exige.
- **Comment** : `gh api users/Farouk-Le-Clebar` renvoie `"type": "Organization"` ; documentation GitHub « Deployments and environments ».
- **Vérifié** : type d'organisation confirmé. Plan gratuit confirmé le 10/12 : `gh api repos/Farouk-Le-Clebar/Cloud-Serverless/rulesets` répond 403 « Upgrade to GitHub Pro or make this repository public to enable this feature ».
- **Limites** : décision en attente : plan Team pour l'organisation, ou dépôt sur un compte personnel avec GitHub Pro (Student Developer Pack). Les relecteurs obligatoires sur un environnement privé exigent GitHub Enterprise : à remplacer par une règle de tags `v*` sur prd et la revue des PR.
- **Questions possibles** : « Pourquoi pas de relecteur obligatoire sur prd ? » → indisponible sur dépôt privé hors Enterprise ; prd n'accepte que les tags `v*`, et `main` exige une PR relue.

### 05. Clé PGP du prof (10/12, Ilhan)

- **Quoi** : clé publique de Jeremie Jaouen rangée dans `prof-jeremie-jaouen.asc` (hors dépôt).
- **Pourquoi** : transmettre au prof un secret (par exemple ses identifiants AWS) que lui seul peut lire.
- **Comment** : `gpg --show-keys --with-fingerprint prof-jeremie-jaouen.asc`.
- **Vérifié** : empreinte `7945 8AF8 9147 89FF 0B1F E206 6112 D9BA 2A84 BE7B`, sous-clé de chiffrement présente.
- **Limites** : utilisateur IAM du prof pas encore créé.
- **Questions possibles** : « Comment avez-vous transmis mes identifiants ? » → chiffrés avec votre clé publique PGP.

### 06. Outils locaux (10/12, Ilhan)

- **Quoi** : AWS CLI 2.43.5 et Terraform 1.17.3 installés sur le poste d'Ilhan.
- **Pourquoi** : prérequis du support C01.
- **Comment** : `brew install awscli`, `brew tap hashicorp/tap`, `brew install hashicorp/tap/terraform`.
- **Vérifié** : `aws --version`, `terraform version`.
- **Limites** : helm et kubectl à installer avant la partie cluster.
- **Questions possibles** : —

### 07. Connexion du CLI AWS sans clé d'accès (10/12, Ilhan)

- **Quoi** : profil CLI `clouding-dev` (région eu-west-3) qui utilise des identifiants temporaires issus de la session console.
- **Pourquoi** : le sujet interdit les clés cloud longue durée ; en local, on s'authentifie par le CLI.
- **Comment** : `aws login --profile clouding-dev` ; Terraform reçoit les identifiants par `eval "$(aws configure export-credentials --profile clouding-dev --format env)"`.
- **Vérifié** : `aws sts get-caller-identity --profile clouding-dev` renvoie le compte `206919231379`.
- **Limites** : session ouverte en root, car aucun utilisateur IAM n'existait encore. À refaire avec l'utilisateur `ilhan.neuville`.
- **Questions possibles** : « Pourquoi pas de clé d'accès ? » → identifiants temporaires, renouvelés automatiquement, rien de durable à faire fuiter.

### 08. Bucket S3 de l'état Terraform, compte dev (10/12, Ilhan)

- **Quoi** : bucket `clouding-dev-tfstate-206919231379` en eu-west-3 : versionné, accès public entièrement bloqué, chiffré (SSE-S3 avec bucket key).
- **Pourquoi** : état distant obligatoire pour travailler à plusieurs (C02). Le backend ne peut pas créer son propre bucket, donc il est créé une fois à la main puis importé dans Terraform. Le versioning permet de revenir à un état précédent.
- **Comment** : `aws s3api create-bucket`, `put-bucket-versioning`, `put-public-access-block`, `put-bucket-encryption`. Verrou par fichier S3 (`use_lockfile = true`, Terraform ≥ 1.10), sans table DynamoDB.
- **Vérifié** : `get-bucket-versioning` → `Enabled` ; `get-public-access-block` → les quatre blocages à `true`.
- **Limites** : bucket pas encore importé dans Terraform (partie 1).
- **Questions possibles** : « Pourquoi pas de table DynamoDB pour le verrou ? » → Terraform sait verrouiller directement dans S3 depuis la 1.10 ; la table DynamoDB est l'ancienne méthode.

### 09. Pile `infra/access` : accès de l'équipe au compte dev (10/12, Ilhan)

- **Quoi** : 12 ressources créées par Terraform : alias de compte `clouding-cloudnative-dev`, groupe `clouding-admins` avec `AdministratorAccess`, utilisateurs `ilhan.neuville`, `louis.huguet` et `julien.dufaur` (e-mail en tag), leur appartenance au groupe, leur mot de passe console initial.
- **Pourquoi** : le sujet demande une pile séparée pour les accès humains, afin qu'un destroy de la fondation ou de l'app ne retire l'accès à personne.
- **Comment** : fichiers `infra/access/{versions,backend,variables,main,outputs}.tf`, `dev.tfvars`, `backends/dev.hcl` ; `terraform init -backend-config=backends/dev.hcl`, `terraform plan -var-file=dev.tfvars`, `terraform apply`. Choix :
  - droits portés par un groupe : un seul endroit à modifier ;
  - `password_reset_required` : le mot de passe initial ne sert qu'une fois ;
  - `ignore_changes` : Terraform ne recrée pas le mot de passe après que l'utilisateur l'a changé ;
  - `force_destroy` : retirer un membre supprime aussi ses clés et sa MFA, sinon la suppression échoue ;
  - alias : adresse de connexion lisible.
- **Vérifié** : plan « 12 to add » ; apply « 12 added » ; `aws iam get-group` liste les 3 utilisateurs ; politique `AdministratorAccess` attachée ; `PasswordResetRequired` à `True` pour les 3 ; l'adresse `https://clouding-cloudnative-dev.signin.aws.amazon.com/console` redirige vers la console. Droits admin prouvés le 10/12 avec `aws iam simulate-principal-policy` : `ec2:CreateVpc`, `iam:CreateRole`, `eks:CreateCluster`, `lambda:CreateFunction` et `s3:CreateBucket` sont `allowed` pour les 3 utilisateurs.
- **Limites** : les mots de passe initiaux sont en clair dans l'état Terraform (bucket privé et chiffré, mots de passe à usage unique) ; l'option `pgp_key` les chiffrerait. MFA non imposée par une politique. Prof pas encore ajouté. Rien n'est commité.
- **Questions possibles** :
  - « Et le moindre privilège ? » → les humains administrent leur propre compte de dev ; le moindre privilège s'applique aux Lambdas, aux rôles de CI et au prof (lecture seule).
  - « Que se passe-t-il si vous détruisez la fondation ? » → rien pour les accès : ils vivent dans une autre pile, avec un autre fichier d'état.

### 10. Transmission des mots de passe initiaux (10/12, Ilhan)

- **Quoi** : mots de passe rangés dans `acces-aws-dev.txt` (permissions 600, hors dépôt, copie sur le bureau d'Ilhan), à transmettre en message privé.
- **Pourquoi** : aucun secret dans le dépôt ni dans un canal partagé.
- **Comment** : `terraform output -json initial_passwords`, écrit avec `umask 077`.
- **Vérifié** : `ls -l` → `-rw-------`.
- **Limites** : envoi à Louis et Julien non confirmé ; fichiers à supprimer après leur première connexion.
- **Questions possibles** : —

### 11. `.gitignore` du dépôt (10/12, Ilhan)

- **Quoi** : exclusion des états Terraform, des plans, des fichiers `.json`, `.env`, `.pem` et `.key`.
- **Pourquoi** : aucun état ni identifiant ne doit être commité (C01).
- **Comment** : `Cloud-Serverless/.gitignore`.
- **Vérifié** : fichier présent ; pas encore commité.
- **Limites** : —
- **Questions possibles** : —

### 12. Guide de configuration du compte prd (10/12, Ilhan)

- **Quoi** : guide pas à pas pour la personne qui crée le compte prd (`~/Desktop/Clouding-config-compte-prd.md` sur le poste d'Ilhan) : même procédure que dev, plus la MFA root, une alerte de budget et l'accès IAM à la facturation. Fichier `infra/access/prd.tfvars` ajouté au dépôt.
- **Pourquoi** : les crédits gratuits ne valent que pour un compte par personne, donc un autre membre crée prd ; le même code Terraform doit produire les mêmes accès sur les deux comptes.
- **Comment** : `aws login --profile clouding-prd`, bucket `clouding-prd-tfstate-<ID>`, `terraform init -reconfigure -backend-config=backends/prd.hcl`, `terraform plan -var-file=prd.tfvars`, `terraform apply`. Le guide contient aussi les entrées de journal à compléter.
- **Vérifié** : `terraform fmt -check` passe sur `prd.tfvars` et `dev.tfvars` ; commandes identiques à celles exécutées avec succès sur dev.
- **Limites** : guide pas encore exécuté sur prd ; `backends/prd.hcl` attend l'ID du compte prd.
- **Questions possibles** : « Comment éviter d'appliquer prd sur l'état de dev ? » → `terraform init -reconfigure` avec le fichier de backend de l'environnement, et `aws sts get-caller-identity` avant chaque apply.

### 13. Région AWS : Paris, eu-west-3 (10/12, Ilhan)

- **Quoi** : tout le projet est en eu-west-3 (Paris) : profils CLI, `dev.tfvars`, `prd.tfvars`, fichiers de backend, bucket d'état dev, guide prd.
- **Pourquoi** : utilisateurs en France, donc latence plus faible ; données hébergées dans l'Union européenne ; tous les services du projet y sont disponibles.
- **Comment** : `region = "eu-west-3"` dans les fichiers de variables et de backend ; `region = eu-west-3` dans `~/.aws/config`.
- **Vérifié** : `aws s3api get-bucket-location --bucket clouding-dev-tfstate-206919231379` renvoie `eu-west-3`.
- **Limites** : la console web garde la dernière région affichée ; la choisir en haut à droite (« Europe (Paris) ») pour voir les ressources. IAM est global et n'a pas de région.
- **Questions possibles** : « Pourquoi pas l'Irlande, souvent moins chère ? » → la différence de prix est faible à notre échelle ; on privilégie la proximité des utilisateurs.

### 14. Point d'étape des prérequis (10/12, Ilhan)

- **Quoi** : état constaté après la configuration des comptes dev et prd.
- **Pourquoi** : savoir ce qui reste avant la clôture des inscriptions (13/12 23:42) et le début de la fondation.
- **Comment** : `aws iam get-account-summary`, `aws budgets describe-budgets`, `aws iam list-mfa-devices`, `aws iam get-user` sur dev ; `git log origin/main` et `gh api …/collaborators` sur le dépôt.
- **Vérifié** :
  - dépôt : premier commit `093fec6` de Julien (arborescence), signé et « Verified » sur GitHub ; @Kloox est collaborateur ;
  - dev : les 3 utilisateurs IAM se sont connectés le 10/12 ; MFA du root **non activée** ; aucun budget ; aucun utilisateur IAM avec MFA.
- **Limites** : compte prd configuré par un coéquipier, non vérifié ici (pas d'accès CLI prd sur ce poste). Prof pas encore présent sur AWS. Commits signés d'Ilhan et de Louis encore à faire.
- **Questions possibles** : « Comment protégez-vous le compte root ? » → MFA, usage réservé à la facturation, travail quotidien par utilisateurs IAM.

### 15. Décision : tout le site en WebSocket, temps réel sans polling (10/12, équipe)

- **Quoi** : le site ne parle au backend que par une **API Gateway WebSocket** : chargement des tuiles (`getTiles`), abonnement aux tuiles visibles (`subscribe` / `unsubscribe`), inspection d'un pixel (`inspect`), dessin au pinceau (`draw`). Chaque pixel modifié est poussé aux navigateurs : écriture dans la table DynamoDB `pixels` → DynamoDB Streams → Lambda de diffusion → `PostToConnection` vers les connexions abonnées à la tuile.
- **Pourquoi** : le sujet interdit le polling et le bouton rafraîchir (pénalisés) ; l'affichage doit être à jour à tout instant. Un seul canal, ouvert en permanence, sert à la fois à envoyer et à recevoir, et seuls les pixels modifiés circulent.
- **Comment** :
  - `$connect` protégé par une Lambda authorizer qui vérifie le jeton de session (`?token=`) ; l'identité reste attachée à la connexion ;
  - table `connections` : connexion → tuiles regardées ; `$disconnect` et les réponses 410 suppriment les connexions fermées ;
  - `draw` passe par un proxy qui envoie dans SQS `pixel-draw` avec `connection_id`, pour que le worker puisse renvoyer un refus (pause, quota) au bon navigateur ;
  - deux exceptions restent en HTTP sur la REST API : `POST /discord`, parce que Discord n'appelle qu'en HTTP, et `POST /auth/discord`, qui échange le code OAuth2 contre le jeton de session.
- **Vérifié** : décision de conception, pas encore implémentée (parties 2 et 3).
- **Limites** :
  - API Gateway coupe une connexion après 10 minutes d'inactivité ou 2 heures : le site se reconnecte et se réabonne tout seul (ce n'est pas du polling) ;
  - un message fait 128 Ko au maximum : tuiles envoyées en couleurs seules, auteur et date à la demande par `inspect`, pinceau envoyé par lots ;
  - l'API WebSocket ne gère pas X-Ray : le `correlation_id` relie les étapes dans les logs, X-Ray couvre les Lambdas.
- **Questions possibles** :
  - « Comment un pixel posé sur Discord arrive-t-il sur le site ? » → `/draw` → REST API → proxy → SQS → `draw-worker` écrit dans DynamoDB → le flux déclenche la Lambda de diffusion → WebSocket → navigateur.
  - « Pourquoi pas du polling ? » → interdit par le sujet ; le polling fait des appels même quand rien ne change, alors que le flux ne déclenche du travail qu'à chaque modification.
  - « Pourquoi Discord n'est pas en WebSocket ? » → Discord envoie ses interactions en HTTPS POST vers une URL ; c'est imposé par Discord.

### 16. Organisation : tâches en issues et projet GitHub (10/12, Ilhan)

- **Quoi** : 66 issues dans `Farouk-Le-Clebar/Cloud-Serverless` : 4 issues parentes (une par partie, plus Commun) et 62 tâches rattachées comme sous-issues. Chaque tâche a un responsable, un jalon, une liste « à faire », un critère « fini quand », ses dépendances et une case pour la PR liée et pour l'entrée du journal. Projet GitHub « Clouding — Cloud & Serverless » avec les champs Partie, Échéance et Status.
- **Pourquoi** : relier chaque tâche à une PR (`Closes #N`), voir qui fait quoi et pour quand, et montrer au jury une organisation traçable.
- **Comment** : labels `partie-1-fondation`, `partie-2-backend`, `partie-3-web`, `commun` ; 8 jalons datés, des prérequis (13/12) à la soutenance (13/02) ; responsables : partie 1 Julien (@Lopotiron), partie 2 Louis (@Xer0ce), partie 3 Ilhan (@IlhanTech). Création par `gh api` et `gh project`.
- **Vérifié** : 66 éléments dans le projet ; issues ouvertes par personne : Julien 29, Louis 25, Ilhan 29 (tâches communes et issues parentes comprises) ; Julien et Louis administrateurs du projet.
- **Limites** : le projet appartient au compte d'Ilhan, car un collaborateur extérieur ne peut pas créer de projet dans l'organisation `Farouk-Le-Clebar`. Il n'apparaît donc pas dans l'onglet Projects du dépôt. Une vue tableau (Board) reste à ajouter à la main dans l'interface.
- **Questions possibles** : « Comment vous êtes-vous organisés ? » → une tâche = une issue = une branche = une PR, relecture croisée, jalons datés, journal par tâche.

### 17. Décision : schéma d'architecture obligatoire, tôt et compris par tous (10/12, équipe)

- **Quoi** : schéma v1 attendu pour le 22/12 (issue #64), tenu à jour dans chaque PR qui change l'architecture ; chacun doit savoir l'expliquer de bout en bout avant le mid-term (issue #66).
- **Pourquoi** : le sujet le rend éliminatoire : sans schéma conforme à la prd, le projet ne peut pas passer. Le jury vérifie aussi que l'équipe le comprend.
- **Comment** : `docs/architecture.md`, source draw.io et export image, icônes officielles AWS ; flux des requêtes et des événements, protocoles, frontières IAM, files et DLQ. Case « schéma mis à jour » ajoutée à chaque tâche qui donne lieu à une PR.
- **Vérifié** : issue #64 au jalon « Socle et pipelines » ; issue #66 au jalon « Mid-term ».
- **Limites** : le schéma n'existe pas encore.
- **Questions possibles** : « Montrez-nous le chemin d'un `/draw` sur le schéma. » → Discord → REST API → proxy (signature) → SQS `discord-commands` → `command-worker` → SQS `pixel-draw` → `draw-worker` → DynamoDB → Streams → diffusion → WebSocket → navigateurs.

### 18. PR de la pile d'accès, du `.gitignore` et du journal (10/12, Ilhan)

- **Quoi** : branche `feature/9-access-stack` partie de `origin/main` (arborescence de Julien), commit signé avec `infra/access/`, `.gitignore` et `docs/journal.md`, PR « Closes #9 » à faire relire par Julien.
- **Pourquoi** : le code qui a créé les accès IAM sur dev n'était que sur le poste d'Ilhan ; l'équipe doit le voir, le relire et repartir de la même version pour prd.
- **Comment** : `git checkout -b feature/9-access-stack origin/main`, commit signé avec la clé SSH d'Ilhan, `git push -u origin feature/9-access-stack`, `gh pr create`.
- **Vérifié** : PR [#67](https://github.com/Farouk-Le-Clebar/Cloud-Serverless/pull/67) ouverte, relecteur Julien ; le commit contient une signature SSH.
- **Limites** : `infra/access/backends/prd.hcl` manque ; il sera ajouté par la personne qui a créé le compte prd, avec l'ID de ce compte.
- **Questions possibles** : « Pourquoi le lock file est-il commité ? » → `.terraform.lock.hcl` fige la version du provider AWS : toute l'équipe et la CI utilisent exactement la même.

### 19. Contexte du projet dans la documentation (10/12, Ilhan)

- **Quoi** : `docs/contexte.md` (sujet, calendrier, notation, attendus, nos choix, risques, comptes, organisation, pièges, liens) et `docs/README.md` (index de la documentation), ajoutés à la PR #67.
- **Pourquoi** : toute l'équipe doit avoir les mêmes informations au même endroit, dans le dépôt, sans dépendre du poste d'Ilhan.
- **Comment** : synthèse du Google Doc du module, de l'intranet et des décisions des entrées 02 à 17.
- **Vérifié** : liens vers le projet GitHub, le journal, le schéma et le sujet présents.
- **Limites** : ID du compte prd à compléter ; contenu du mid-term non publié par le prof.
- **Questions possibles** : —

### 20. Compte prd : accès IAM et état Terraform (10/12, Louis)

- **Quoi** : même configuration que sur dev, appliquée au compte prd `306618892472` : bucket S3 d'état, pile `infra/access` (alias `clouding-cloudnative-prd`, groupe `clouding-admins`, 3 utilisateurs IAM), fichier `infra/access/backends/prd.hcl`.
- **Pourquoi** : chacun de nous se connecte à la prd avec son utilisateur IAM, sans passer par le root ; le bucket d'état est nécessaire avant toute autre pile.
- **Comment** : `aws login --profile clouding-prd`, bucket `clouding-prd-tfstate-306618892472` créé à la main (versioning, accès public bloqué, chiffrement AES256), puis `terraform init -reconfigure -backend-config=backends/prd.hcl`, `plan`, `apply`. Mots de passe initiaux transmis en message privé.
- **Vérifié** : `Plan: 12 to add, 0 to change, 0 to destroy`, puis `Apply complete! Resources: 12 added, 0 changed, 0 destroyed.` ; le groupe contient les 3 utilisateurs, la politique `AdministratorAccess` est attachée, `PasswordResetRequired` vaut `true` pour les 3 ; la connexion à la console d'un utilisateur IAM fonctionne.
- **Limites** : les mots de passe initiaux sont en clair dans l'état Terraform (bucket privé et chiffré, mots de passe à usage unique) ; la MFA des utilisateurs IAM n'est pas imposée par une politique.
- **Questions possibles** : « Pourquoi le bucket d'état n'est-il pas créé par Terraform ? » → Terraform a besoin de son état avant de créer quoi que ce soit : le bucket est donc créé une fois à la main.

### 21. Backend de la fondation et import des buckets d'état (11/12, Julien)

- **Quoi** : `infra/foundation` branché sur le bucket d'état de chaque compte (clé `foundation/terraform.tfstate`, verrou S3 `use_lockfile`) + squelette (versions, variables, tfvars) ; dans `infra/access/state.tf`, les buckets d'état dev et prd et leurs réglages (versioning, blocage d'accès public, chiffrement AES256 + bucket key, SSE-C bloqué) sont importés via des blocs `import {}`, avec `prevent_destroy` sur le bucket. Issue #18.
- **Pourquoi** : un état par pile dans le même bucket (clés distinctes) ; les buckets créés à la main échappaient à Terraform : aucune détection de dérive, aucune protection contre la suppression. Import dans access car cette pile n'est jamais détruite.
- **Comment** : nom du bucket calculé `clouding-<env>-tfstate-<account_id>` via `data.aws_caller_identity` ; blocs `import` relus en PR et sans effet une fois l'import fait ; `terraform init -backend-config=backends/<env>.hcl`.
- **Vérifié** : `terraform fmt` et `terraform validate` OK sur les deux piles ; à compléter : `terraform init` foundation sur dev et prd, `terraform plan` access attendu `4 to import, 0 to add, 0 to change, 0 to destroy`.
- **Limites** : pas de politique TLS-only ni de cycle de vie des anciennes versions d'état ; l'import doit être appliqué une fois par compte.
- **Questions possibles** : « Pourquoi ne pas créer le bucket d'état avec Terraform ? » → la pile a besoin de son état avant de créer quoi que ce soit ; on le crée à la main puis on l'importe. « Que se passe-t-il si on lance destroy sur access ? » → `prevent_destroy` fait échouer le plan avant toute suppression.

### 22. Réseau de la fondation : VPC sur 2 zones, NAT en prd (11/12, Julien)

- **Quoi** : `infra/foundation/network.tf` : VPC, IGW, sous-réseaux publics /24 et privés /20 sur eu-west-3a et eu-west-3b, tables de routage, NAT Gateway unique activée par `enable_nat` (prd). CIDR dev 10.0.0.0/16, prd 10.1.0.0/16 ; tags EKS sur les sous-réseaux. Issue #19.
- **Pourquoi** : sujet §2.1 (réseau, NAT/egress, routage du cluster) ; les nœuds EKS des runners en privé sortent par le NAT ; NAT seulement en prd car c'est la seule ressource réseau payante et rien ne tourne dans le VPC sur dev ; /20 en privé car le CNI VPC d'EKS donne une IP du VPC à chaque pod ; CIDR distincts pour pouvoir relier les VPC un jour sans conflit.
- **Comment** : ressources natives (pas de module communautaire) en `for_each` sur une map zone → CIDR ; `count = var.enable_nat ? 1 : 0` pour EIP, NAT et route privée ; workflow `init` → `fmt` → `validate` → `plan` → `apply` → `destroy` → `apply` sur dev.
- **Vérifié** : `terraform fmt` et `validate` OK ; à compléter avec les résultats du plan/apply/destroy/apply dev.
- **Limites** : un seul NAT (si eu-west-3a tombe, les privés de eu-west-3b perdent la sortie) : compromis coût assumé ; pas de Flow Logs ni d'endpoint S3 pour l'instant.
- **Questions possibles** : « Pourquoi un seul NAT ? » → ~0,05 $/h par NAT, la haute dispo des runners de CI ne le justifie pas. « Pourquoi pas d'IP publique automatique sur les sous-réseaux publics ? » → rien n'y tourne à part le NAT ; les nœuds sont en privé. « Que reste-t-il après destroy ? » → rien de facturable : la pile ne contient que des ressources réseau.

### 23. Accès CI à AWS par OIDC (11/12, Julien)

- **Quoi** : dans `infra/access`, par compte (dev, prd) : fournisseur OIDC `token.actions.githubusercontent.com`, rôle `clouding-<env>-github-deployer`, politiques `...-github-deployer-state|network` ; workflow `.github/workflows/aws-oidc-check.yml` qui assume le rôle et lance `aws sts get-caller-identity`. Issue #20.
- **Pourquoi** : sujet §2.1 (OIDC : identifiants courts, limités au dépôt et à l'environnement, aucune clé longue durée dans GitHub) et §5.4 (moindre privilège).
- **Comment** : confiance sur `aud = sts.amazonaws.com` et `sub = repo:Farouk-Le-Clebar/Cloud-Serverless:environment:<env>` (strict). Droits limités à ce que les piles déploient aujourd'hui : `state` = lister le bucket et lire/écrire `foundation/*` (l'état `access/` n'est couvert par aucun Allow) ; `network` = les seules actions EC2 de `infra/foundation/network.tf` (VPC, sous-réseaux, IGW, routes, EIP, NAT, tags), bornées à eu-west-3. Pile appliquée à la main par un admin (bootstrap). Variables `AWS_ROLE_ARN` et `AWS_REGION` posées par environnement avec `gh variable set` (cf. `docs/README.md`). Action `aws-actions/configure-aws-credentials` épinglée sur le SHA du tag v6.3.2.
- **Vérifié** : `terraform fmt` et `validate` OK ; run `aws-oidc-check` : à faire après l'apply.
- **Limites** : les actions EC2 sont bornées par région mais pas par ressource (ID générés par AWS) ; chaque nouvelle brique (EKS, runners, serverless) devra ajouter ses droits dans `infra/access` ; dès que le deployer créera des rôles IAM (EKS), il faudra une permissions boundary pour empêcher l'auto-escalade ; un job `plan` de PR doit déclarer `environment: dev|prd`, sinon le `sub` ne correspond pas.
- **Questions possibles** : « Pourquoi `sub` sur l'environnement et pas sur la branche ? » → l'environnement porte les règles de protection (relecteurs sur prd) et ne dépend pas du nom d'une branche. « Pourquoi si peu de droits ? » → moindre privilège : le rôle n'a que les actions des ressources déjà écrites ; un droit s'ajoute avec la ressource qui en a besoin. « Et si un fork lance le workflow ? » → le `sub` contient le dépôt : le jeton d'un fork est refusé par AWS ; les forks n'ont de toute façon ni variables ni environnements. « Pourquoi pas de thumbprint ? » → AWS valide la chaîne TLS de GitHub avec ses CA de confiance ; le thumbprint n'est plus utilisé pour ce fournisseur.

### 24. Point d'étape et accès au projet GitHub (11/12, Ilhan)

- **Quoi** : relecture de ce qui a été fusionné (PR #67, #68, #69), vérification du compte prd et diagnostic de l'accès de Julien et Louis au projet GitHub.
- **Pourquoi** : Julien et Louis disaient ne pas avoir accès au projet ; il faut aussi confirmer que ce qui est écrit dans le journal correspond à l'état réel des comptes.
- **Comment** : `gh api` (PR, relectures, signatures), page « Manage access » du projet, `linkProjectV2ToRepository`, `terraform plan` sur prd avec l'utilisateur IAM `ilhan.neuville` (`aws login --profile clouding-prd`), `aws iam` et `aws budgets`.
- **Vérifié** :
  - les 12 commits de `main` sont « Verified » ; chaque PR a été approuvée par un autre membre avant fusion ;
  - Julien et Louis sont « Admin » du projet ; le projet ne peut pas être relié au dépôt : GitHub répond « Only projects owned by the same owner as the repository can be linked » (projet personnel, dépôt d'organisation). Le lien est à sens unique : le projet contient 67 éléments du dépôt (issue #36 et PR #67 comprises), mais le dépôt annonce 0 projet et l'issue #36 n'affiche aucun projet ;
  - prd : `infra/access` → « No changes » (import des buckets d'état déjà appliqué) ; `infra/foundation` → « 16 to add » (réseau non appliqué sur prd, NAT comprise, comme prévu) ; MFA du root active ; aucun budget ; aucun utilisateur IAM avec MFA ; une clé d'accès longue durée pour `julien.dufaur`.
- **Limites** :
  - `.gitignore` contient `*.md` depuis le commit `8642d17` : tout nouveau fichier Markdown est ignoré (`git check-ignore` le confirme pour `docs/contrats.md`) ;
  - dev : seule `infra/access` a été revérifiée (aucune dérive, voir entrée 24) ; la fondation dev n'a pas été replanifiée ;
  - entrées 21 et 22 encore « à compléter ».
- **Questions possibles** : « Comment savez-vous que l'état réel correspond au code ? » → `terraform plan` sans changement sur la pile concernée ; c'est la détection de dérive.

### 25. Accès du prof : utilisateur IAM `kloox` en lecture seule (11/12, Ilhan)

- **Quoi** : dans `infra/access/instructor.tf`, groupe `clouding-instructor` (`ReadOnlyAccess`, `AWSBillingReadOnlyAccess`, `IAMUserChangePassword`) et utilisateur `kloox` (connexion console seulement, aucune clé d'accès), mot de passe initial chiffré avec la clé PGP du prof. Appliqué sur dev ; prd à appliquer par Louis avec le même code.
- **Pourquoi** : le sujet demande que le prof voie les ressources et la facturation des deux environnements (§1.3, C01 §4.3), avec des identifiants transmis de façon sûre.
- **Comment** :
  - clé publique du prof convertie en binaire (`gpg --dearmor`) et versionnée dans `infra/access/keys/kloox.gpg` ; `pgp_key = filebase64(...)` : Terraform ne garde que le mot de passe chiffré, jamais en clair ;
  - `IAMUserChangePassword` est nécessaire : sans lui, un utilisateur en lecture seule ne peut pas changer le mot de passe initial imposé ;
  - connexion du CLI dev refaite avec l'utilisateur IAM `ilhan.neuville` (fin de l'usage du root dans le terminal) ; `terraform plan -var-file=dev.tfvars` puis `apply`.
- **Vérifié** : plan « 7 to add, 0 to change, 0 to destroy » ; « Apply complete! Resources: 7 added » ; `gpg --list-packets` sur le mot de passe chiffré → destinataire `601A5FF51F5B1DFD` (sous-clé de chiffrement du prof) ; `simulate-principal-policy` pour `kloox` : `ec2:DescribeVpcs`, `lambda:ListFunctions`, `ce:GetCostAndUsage` autorisés ; `ec2:CreateVpc`, `iam:CreateUser`, `s3:DeleteBucket` refusés ; `iam:ChangePassword` autorisé sur son propre utilisateur ; aucune clé d'accès.
- **Limites** : la lecture de la facturation n'est effective qu'une fois « IAM user and role access to Billing information » activé par le root de chaque compte. `ReadOnlyAccess` permet de lire l'état Terraform dans S3, qui contient les mots de passe initiaux de l'équipe (déjà changés, à usage unique). Prd pas encore appliqué.
- **Questions possibles** : « Comment m'avez-vous transmis mon mot de passe ? » → chiffré par Terraform avec votre clé publique PGP ; seul votre clé privée le déchiffre, et il n'existe en clair nulle part chez nous.
