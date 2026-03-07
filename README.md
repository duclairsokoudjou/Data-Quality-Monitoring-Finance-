#  Projet - Data Quality & Monitoring
### Pipeline de qualité des données alimentaires - Open Food Facts

Dashboard Preview<img width="1870" height="1075" alt="image" src="https://github.com/user-attachments/assets/71551cd8-3b5c-477b-a2af-7913b807c448" />


---

##  Description

Ce projet construit un pipeline complet de **Data Quality Monitoring** sur la base Open Food Facts — 500 000 produits alimentaires mondiaux.

L'objectif : détecter, quantifier et visualiser automatiquement les anomalies de données (valeurs aberrantes, incohérences métier, champs manquants) et produire un score de qualité par produit.

**Résultat clé** : Score qualité global de **38/100** — seulement **3.9%** des produits ont un profil nutritionnel complet.

---

##  Stack Technique

| Outil | Rôle |
|---|---|
| **Python** (pandas, sqlalchemy) | Ingestion des données brutes |
| **PostgreSQL** | Data Warehouse |
| **dbt Core** | Transformation, tests qualité, documentation |
| **Power BI** | Dashboard Data Health |

---

##  Architecture du Pipeline

```
Open Food Facts (CSV 3GB)
        ↓
Python (ingestion)
        ↓
PostgreSQL raw.raw_products (500K lignes)
        ↓
dbt staging → stg_products (nettoyage + flags anomalies)
        ↓
dbt intermediate → int_products_scored (score qualité 0-100)
        ↓
dbt marts → mart_data_quality / mart_anomalies / mart_duplicates
        ↓
Power BI Dashboard "Data Health"
```

---

##  Dashboard Power BI — 4 Pages

### Page 1 — Vue d'ensemble Data Health
Vue ensemble<img width="1870" height="1075" alt="image" src="https://github.com/user-attachments/assets/927f37fc-9bd3-4c9f-befa-298ad0494b6e" />


- Score global de qualité : **38/100**
- Taux de complétude par champ (10 champs analysés)
- Répartition Haute / Moyenne / Faible qualité

### Page 2 — Anomalies Détectées
Anomalies<img width="1812" height="1042" alt="image" src="https://github.com/user-attachments/assets/7f99e2d3-10ed-4296-b9da-fe0a64288c0d" />


- Catalogue complet des anomalies par type et sévérité
- Top 10 produits en doublon
- Détail interactif filtrables par type d'anomalie

### Page 3 — Analyse Nutritionnelle (1)
Nutrition 1<img width="1818" height="1062" alt="image" src="https://github.com/user-attachments/assets/0a88b397-d95c-4447-8e94-0553c42e9ad1" />


- Répartition Nutriscore A → E
- Répartition NOVA 1 → 4
- Produits sains vs ultra-transformés

### Page 4 — Analyse Nutritionnelle (2)
Nutrition 2<img width="1808" height="1075" alt="image" src="https://github.com/user-attachments/assets/c729d23a-a25d-4c5c-91ef-4aea8b8e22e1" />


- Complétude des valeurs nutritionnelles
- Valeurs aberrantes détectées par type
- Anomalies nutritionnelles critiques

---

##  Tests dbt — Règles Métier

| Test | Type | Résultat |
|---|---|---|
| `assert_energy_positive` | Valeur impossible |  12 557 produits |
| `assert_nutriscore_valid` | Valeur invalide |  262 069 produits |
| `assert_nova_coherent` | Incohérence métier |  11 166 produits |
| `assert_macros_sum_plausible` | Valeur impossible |  95 produits |
| `assert_no_negative_nutrients` | Valeur impossible |  PASS |

---

## Insights Clés

- **96%** des produits n'ont pas de valeurs nutritionnelles complètes
- **56%** des produits ont au moins une anomalie détectée
- **11 166** produits ultra-transformés (NOVA 4) classés Nutriscore A - incohérence métier
- **12 557** produits avec une valeur énergétique aberrante (> 900 kcal/100g)
- **68%** des produits ont une qualité de données **Faible**

---

## Lancer le Projet

### Prérequis
```
Python 3.10+
PostgreSQL 14+
dbt Core 1.11+
```

### Installation
```bash
# Cloner le repo
git clone https://github.com/TON_USERNAME/projet_data_quality.git
cd projet_data_quality

# Créer l'environnement virtuel
python -m venv venv
venv\Scripts\activate

# Installer les dépendances
pip install pandas sqlalchemy psycopg2-binary
```

### Ingestion des données

# Télécharger Open Food Facts
# https://static.openfoodfacts.org/data/en.openfoodfacts.org.products.csv.gz
# Placer le fichier dans data/raw/off_products.csv

# Lancer l'ingestion
python scripts/01_ingest_off.py

### Pipeline dbt
```bash
cd data_quality_dbt

# Lancer les transformations
dbt run

# Lancer les tests qualité
dbt test

# Générer la documentation
dbt docs generate && dbt docs serve
```

---

## Structure du Projet

```
projet_data_quality/
├── data/
│   ├── raw/                    # Données brutes OFF
│   └── processed/              # Rapport audit JSON
├── scripts/
│   ├── 01_ingest_off.py        # Ingestion PostgreSQL
│   └── 02_audit_baseline.py    # Audit qualité initial
├── data_quality_dbt/
│   ├── models/
│   │   ├── staging/
│   │   │   ├── stg_products.sql        # Nettoyage + flags
│   │   │   ├── stg_products.yml        # Tests génériques
│   │   │   └── sources.yml
│   │   ├── intermediate/
│   │   │   └── int_products_scored.sql # Score qualité 0-100
│   │   └── marts/
│   │       ├── mart_data_quality.sql   # KPIs agrégés
│   │       ├── mart_anomalies.sql      # Catalogue anomalies
│   │       └── mart_duplicates.sql     # Détection doublons
│   └── tests/
│       ├── assert_energy_positive.sql
│       ├── assert_nutriscore_valid.sql
│       ├── assert_nova_coherent.sql
│       ├── assert_macros_sum_plausible.sql
│       └── assert_no_negative_nutrients.sql
└── screenshots/                # Screenshots dashboard
```

---

## Auteur : Duclair SOKOUDJOU
## Mail : duclairsokoudjou@gmail.com
## Linkedin : https://www.linkedin.com/feed/

Analytics Engineer
Stack : Python • PostgreSQL • dbt Core • Power BI
