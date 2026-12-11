# Documentation

| Document | Contenu |
|---|---|
| [contexte.md](contexte.md) | Le sujet, le calendrier, la notation, les attendus, nos choix, les comptes, l'organisation |
| [architecture.md](architecture.md) | Le schéma d'architecture AWS (obligatoire, mis à jour à chaque changement d'architecture) |
| [journal.md](journal.md) | Le journal de soutenance : chaque tâche faite, pourquoi, comment, la preuve et les questions probables du jury |

Avancement et tâches : [projet GitHub](https://github.com/users/IlhanTech/projects/1).

## Accès CI à AWS (OIDC)

Le CI n'a aucune clé AWS. GitHub Actions présente un jeton OIDC à AWS STS (`AssumeRoleWithWebIdentity`).
STS rend des identifiants courts pour le rôle `clouding-<env>-github-deployer`.
Le rôle n'accepte que ce dépôt et l'environnement GitHub correspondant (`sub` = `repo:Farouk-Le-Clebar/Cloud-Serverless:environment:<env>`).

Prérequis : les environnements GitHub `dev` et `prd` existent, et on a les droits admin du dépôt.

Bootstrap (un admin, une fois par compte, car le rôle CI ne peut pas se créer lui-même) :

```bash
terraform -chdir=infra/access init -backend-config=backends/dev.hcl
terraform -chdir=infra/access apply -var-file=dev.tfvars
```

Poser les variables de l'environnement `dev` :

```bash
gh variable set AWS_ROLE_ARN --env dev --body "$(terraform -chdir=infra/access output -raw github_deployer_role_arn)"
gh variable set AWS_REGION --env dev --body eu-west-3
```

Idem pour `prd`, après `init -reconfigure` et `apply` sur le backend prd :

```bash
terraform -chdir=infra/access init -reconfigure -backend-config=backends/prd.hcl
terraform -chdir=infra/access apply -var-file=prd.tfvars
gh variable set AWS_ROLE_ARN --env prd --body "$(terraform -chdir=infra/access output -raw github_deployer_role_arn)"
gh variable set AWS_REGION --env prd --body eu-west-3
```

Vérifier (une fois le workflow mergé sur `main`) :

```bash
gh workflow run aws-oidc-check.yml
```

Avant le merge, `workflow_dispatch` n'est visible que si le fichier existe sur la branche par défaut. Pour tester une branche où il existe déjà, ajouter `--ref <branche>`.

Le job `whoami` doit afficher l'ARN du rôle assumé, pour `dev` et pour `prd`.
