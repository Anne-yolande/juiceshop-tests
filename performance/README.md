# Tests de charge et de stress - OWASP Juice Shop

Les plans `juice_shop_charge.jmx` et `juice_shop_stress.jmx` rejouent un parcours REST
sur l'instance locale Juice Shop : accueil, recherche, catalogue, connexion et lecture du
panier. Ils sont prévus pour Apache JMeter 5.6.3 et produisent un fichier `.jtl` ainsi qu'un
rapport HTML.

## Prérequis

- Docker Desktop démarré.
- Apache JMeter 5.6.3 ou une version ultérieure et Java 8 ou ultérieur.
  Télécharger JMeter depuis <https://jmeter.apache.org/download_jmeter.cgi> et ajouter
  son dossier `bin` au `PATH` pour pouvoir appeler `jmeter` depuis PowerShell.
- Juice Shop disponible uniquement sur `http://127.0.0.1:3000`.
- Un compte local de test : `testeur1@example.com` / `Test@12345`.

Les identifiants par défaut sont dans les plans. Pour les remplacer, passer
`-Jemail=... -Jpassword=...` à JMeter. Ne pas utiliser de compte réel.

## Démarrer et vérifier Juice Shop

Depuis la racine du dépôt, dans PowerShell :

```powershell
docker pull bkimminich/juice-shop
docker run -d -p 127.0.0.1:3000:3000 --name juiceshop bkimminich/juice-shop
docker ps --filter "name=juiceshop"
Invoke-WebRequest -Uri http://127.0.0.1:3000 -UseBasicParsing |
    Select-Object -ExpandProperty StatusCode
```

Le dernier résultat attendu est `200`. Si le conteneur existe déjà, vérifiez-le avec
`docker ps` et ne relancez pas `docker run`. Créez le compte de test dans l'interface
Juice Shop avant le test si nécessaire.

Vérifier les outils :

```powershell
java -version
jmeter -v
```

Si `jmeter` n'est pas reconnu, ajoutez le dossier `bin` de JMeter au `PATH`, ou pour le
terminal courant :

```powershell
$env:PATH = 'C:\apache-jmeter-5.6.3\bin;' + $env:PATH
```

Adaptez ce chemin à l'emplacement où JMeter a été extrait.

## Rapport de charge nominale (TC-PERF-01)

Profil : 50 utilisateurs, montée en 60 secondes, palier de 300 secondes, délai de réflexion
de 1 à 3 secondes. Critères proposés : moins de 1 % d'erreurs, temps moyen inférieur à
800 ms, 95e centile inférieur à 2 000 ms et débit stable pendant le palier. Ces indicateurs
sont à lire dans le rapport HTML.

```powershell
$base = "results\jmeter\charge_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
New-Item -ItemType Directory -Force -Path 'results\jmeter' | Out-Null
jmeter -n -t performance\juice_shop_charge.jmx `
  '-Jhost=127.0.0.1' '-Jport=3000' `
  '-Jthreads=50' '-Jrampup=60' '-Jduration=300' `
  '-Jthink_min=1000' '-Jthink_range=2000' `
  -l "${base}.jtl" -e -o "${base}_html"
```

## Rapports de stress par paliers (TC-PERF-02)

Exécutez les paliers **séquentiellement**, jamais en parallèle. Chaque palier dure
300 secondes après sa montée. Réinitialisez le conteneur et recréez le compte de test
entre les paliers (voir ci-dessous). Ouvrez/zippez chaque rapport avant de réaffecter
`$base`.

```powershell
$n = 100
$base = "results\jmeter\stress_${n}_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
New-Item -ItemType Directory -Force -Path 'results\jmeter' | Out-Null
jmeter -n -t performance\juice_shop_stress.jmx `
  '-Jhost=127.0.0.1' '-Jport=3000' `
  "-Jthreads=$n" "-Jrampup=$n" -Jduration=300 `
  -Jthink_min=200 -Jthink_range=400 `
  -l "${base}.jtl" -e -o "${base}_html"
```

Après avoir relevé le rapport, réinitialisé Juice Shop et recréé le compte de test,
exécutez le palier suivant en reprenant les mêmes commandes avec ces valeurs :

| Palier | `-Jthreads` | `-Jrampup` | Commande pour créer le nom de sortie |
| --- | ---: | ---: | --- |
| 200 | 200 | 200 | `$n = 200; $base = "results\jmeter\stress_${n}_$(Get-Date -Format 'yyyyMMdd_HHmmss')"` |
| 400 | 400 | 400 | `$n = 400; $base = "results\jmeter\stress_${n}_$(Get-Date -Format 'yyyyMMdd_HHmmss')"` |
| 800 | 800 | 800 | `$n = 800; $base = "results\jmeter\stress_${n}_$(Get-Date -Format 'yyyyMMdd_HHmmss')"` |

Pour chacun, relancez la commande `jmeter` du bloc ci-dessus après avoir défini `$n` et
`$base`. Le temps de montée est égal au nombre d'utilisateurs en secondes.

Pour surveiller les ressources dans une deuxième fenêtre PowerShell :

```powershell
docker stats juiceshop
```

Le seuil de rupture proposé est le premier palier dépassant 5 % d'erreurs ou un 95e
centile supérieur à 5 secondes. Arrêtez la campagne si le conteneur s'arrête ou si la
machine devient instable. Après le dernier palier, relancez le test de charge nominale
pour vérifier la reprise.

## Réinitialisation entre les paliers

Le dossier de test demande une remise à zéro avant chaque palier. **Cela supprime le
conteneur et ses données locales** : ne le faites que pour le conteneur de test nommé
`juiceshop`. Après le redémarrage, recréez le compte de test avant le prochain palier.

```powershell
docker rm -f juiceshop
docker run -d -p 127.0.0.1:3000:3000 --name juiceshop bkimminich/juice-shop
Invoke-WebRequest -Uri http://127.0.0.1:3000 -UseBasicParsing |
    Select-Object -ExpandProperty StatusCode
```

N'exécutez ces plans que contre cette instance locale : la cible doit rester
`127.0.0.1:3000`. Les mesures sont relatives à la machine qui fait tourner JMeter et Docker ;
elles ne constituent pas une estimation de capacité de production.

## Ouvrir et récupérer les rapports

Chaque exécution crée :

- un fichier brut `results\jmeter\<nom>.jtl` ;
- un dossier `results\jmeter\<nom>_html` contenant `index.html` et ses ressources.

Pour ouvrir le rapport de la dernière exécution, utilisez la valeur courante de `$base` :

```powershell
Invoke-Item "${base}_html\index.html"
```

Pour partager le rapport, archivez **tout le dossier HTML** (pas seulement `index.html`) :

```powershell
Compress-Archive -Path "${base}_html\*" -DestinationPath "${base}_html.zip"
```

Le fichier ZIP se trouve dans `results\jmeter` et peut être copié ou téléversé comme
n'importe quel fichier. Les noms horodatés évitent d'écraser les résultats précédents ;
le répertoire donné à `-o` doit être absent ou vide.
