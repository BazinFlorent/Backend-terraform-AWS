# Projet de gestion du backend Terraform pour AWS

## 📌 Objectif

Ce projet déploie et standardise le backend Terraform partagé utilisé par les autres projets d’infrastructure AWS.

Il fournit les composants nécessaires pour :

* Stocker les fichiers `tfstate`
* Sécuriser les accès concurrents
* Garantir l’intégrité du state
* Appliquer des conventions de nommage cohérentes

Ce backend est destiné à être mutualisé par plusieurs projets Terraform.

---

# 🧱 Composants déployés

## 1️⃣ Bucket S3 – Stockage des fichiers `tfstate`

Rôle :

* Stockage des fichiers d’état Terraform
* Versioning des états
* Centralisation du state pour plusieurs projets

Chaque projet Terraform utilise une clé (`key`) différente dans le bucket afin d’isoler ses states.

Exemple :

```hcl
backend "s3" {
  bucket         = "nom-du-bucket-backend"
  key            = "projet-a/terraform.tfstate"
  region         = "eu-west-1"
  dynamodb_table = "nom-table-locks"
}
```

Bonnes pratiques recommandées :

* Versioning activé
* Chiffrement activé
* Blocage des accès publics
* Politique IAM minimale

---

## 2️⃣ Table DynamoDB – Gestion des locks

Rôle :

* Empêcher les modifications concurrentes du même `tfstate`
* Garantir qu’un seul `terraform apply` s’exécute à la fois

Fonctionnement :

* Lors d’un `plan` ou `apply`, Terraform crée un lock dans la table
* À la fin de l’exécution, le lock est supprimé
* En cas d’erreur, un `terraform force-unlock` peut être nécessaire

Caractéristiques techniques :

* Mode `PAY_PER_REQUEST`
* Clé primaire `LockID` (String)
* Aucun index secondaire requis

---

# 🏷️ Convention de nommage

Le projet applique une norme de nommage standardisée afin de :

* Garantir l’uniformité
* Faciliter la lecture multi-environnements
* Simplifier la gouvernance

## Structure générale recommandée

```
<organisation>-<contexte>-<environnement>-<composant>
```

Exemples :

```
acme-infra-shared-tfstate
acme-infra-shared-tflocks
```

## Environnements possibles

* `dev`
* `staging`
* `prod`
* `shared` (backend mutualisé)

---

# 🏷️ Stratégie de tagging

Les ressources sont taguées via `default_tags`.

Tags standards :

```
ManagedBy   = Terraform
Purpose     = Terraform backend
Environment = shared
```

Objectifs :

* Identification claire du rôle de la ressource
* Filtrage via Resource Groups
* Gouvernance des coûts
* Audit facilité

---

# 📂 Structure recommandée des states dans S3

Organisation des clés :

```
<projet>/<environnement>/terraform.tfstate
```

Exemples :

```
network/dev/terraform.tfstate
eks/prod/terraform.tfstate
```

Cela permet :

* Isolation logique
* Lecture claire
* Automatisation CI/CD simplifiée

---

# ⚙️ Utilisation par un projet Terraform consommateur

Dans un projet utilisant ce backend :

```hcl
terraform {
  backend "s3" {
    bucket         = "backend-bucket"
    key            = "mon-projet/dev/terraform.tfstate"
    region         = "eu-west-1"
    dynamodb_table = "backend-locks"
    encrypt        = true
  }
}
```

Puis initialisation :

```bash
terraform init
```

---

# 🔐 Architecture logique

Schéma simplifié du fonctionnement :

```
                +-----------------------+
                |   Projet Terraform    |
                |  (plan / apply)       |
                +-----------+-----------+
                            |
                            |
                +-----------v-----------+
                |        Backend        |
                |        S3             |
                |  (Stockage tfstate)   |
                +-----------+-----------+
                            |
                            |
                +-----------v-----------+
                |      DynamoDB         |
                |   (Lock temporaire)   |
                +-----------------------+
```

Responsabilités :

| Composant | Responsabilité                  |
| --------- | ------------------------------- |
| S3 Bucket | Stockage des fichiers `tfstate` |
| DynamoDB  | Gestion des locks               |
| IAM       | Contrôle d’accès                |
| Terraform | Orchestration                   |

---

# 📌 Responsabilités du projet

Ce projet backend :

* Ne déploie aucune infrastructure métier
* Ne contient aucun state applicatif
* Sert uniquement de fondation partagée

Il doit rester :

* Stable
* Peu modifié
* Versionné prudemment

---

# ✅ Résumé

Ce projet fournit :

* Un stockage centralisé et sécurisé des states
* Un mécanisme de locking robuste
* Une convention de nommage claire
* Une base standard pour tous les projets Terraform AWS
