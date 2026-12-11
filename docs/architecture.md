# Architecture

## Réseau (pile foundation)

Chaque environnement a son VPC `clouding-<env>-vpc` (dev `10.0.0.0/16`, prd `10.1.0.0/16`, distincts pour pouvoir les relier un jour). Il s'étend sur deux zones, eu-west-3a et eu-west-3b, avec dans chacune un sous-réseau public /24 et un sous-réseau privé /20. Les publics sont routés vers l'Internet Gateway ; les privés partagent une table de routage dont la sortie `0.0.0.0/0` passe par une NAT Gateway unique, placée en eu-west-3a et créée **en prd uniquement** (`enable_nat`) : sur dev, les privés n'ont aucune sortie. Les sous-réseaux privés accueilleront les nœuds EKS des runners (prd) et portent le tag `kubernetes.io/role/internal-elb` ; les publics portent `kubernetes.io/role/elb`.

L'application serverless (Lambda, API Gateway, DynamoDB, S3) n'utilise pas le VPC.

## Accès CI (OIDC)

GitHub Actions s'authentifie sans clé : il présente un jeton OIDC à STS (`AssumeRoleWithWebIdentity`) et obtient le rôle `clouding-<env>-github-deployer` (un par compte, créé par la pile access). Ce rôle n'a que les droits des piles déjà écrites (aujourd'hui : réseau de foundation et son state) ; chaque nouvelle brique ajoute ses droits dans sa PR.

```mermaid
flowchart LR
    GH["GitHub Actions<br/>environnement dev ou prd"]
    STS["AWS STS<br/>AssumeRoleWithWebIdentity"]
    Role["Rôle clouding-env-github-deployer"]
    Piles["Piles foundation<br/>et serverless"]
    GH -->|"jeton OIDC"| STS
    STS -->|"identifiants courts"| Role
    Role --> Piles
```

```mermaid
flowchart TB
    Internet(("Internet"))
    IGW["Internet Gateway"]
    Internet <--> IGW

    subgraph VPC["VPC clouding-env-vpc (dev 10.0.0.0/16, prd 10.1.0.0/16)"]
        RTpub["Table de routage publique<br/>0.0.0.0/0 vers IGW"]
        RTpriv["Table de routage privée partagée<br/>prd : 0.0.0.0/0 vers NAT<br/>dev : pas de sortie"]

        subgraph AZA["eu-west-3a"]
            PubA["Sous-réseau public /24<br/>tag elb"]
            PrivA["Sous-réseau privé /20<br/>tag internal-elb<br/>nœuds EKS runners (prd)"]
            NAT["NAT Gateway + EIP<br/>prd uniquement (enable_nat)"]
            PubA --- NAT
        end

        subgraph AZB["eu-west-3b"]
            PubB["Sous-réseau public /24<br/>tag elb"]
            PrivB["Sous-réseau privé /20<br/>tag internal-elb<br/>nœuds EKS runners (prd)"]
        end

        RTpub --- PubA
        RTpub --- PubB
        RTpriv --- PrivA
        RTpriv --- PrivB
        RTpriv -.->|"prd"| NAT
    end

    IGW <--> RTpub
    NAT --> IGW
```
