# Tests automatisés Juice Shop

Projet de test automatisé (Robot Framework + SeleniumLibrary) sur OWASP Juice Shop.

## Prérequis
- Docker Desktop
- Python 3
- pip install robotframework robotframework-seleniumlibrary
- Firefox

## Lancer l'application
docker run -d -p 127.0.0.1:3000:3000 --name juiceshop bkimminich/juice-shop
(puis http://localhost:3000)

## Lancer les tests
python -m robot -d results tests/

## Tests actuels
- Ouverture de Juice Shop (vérification du titre)
- Connexion avec mauvais mot de passe

## À venir
Tests rédigés par le Test Analyst : inscription, connexion, recherche, panier.