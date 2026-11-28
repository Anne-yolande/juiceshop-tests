pipeline {
    agent any

    options {
        timestamps()
        skipDefaultCheckout(true)
        timeout(time: 120, unit: 'MINUTES')
    }

    stages {

        stage('Recuperation du projet') {
            steps {
                checkout scm
                bat 'git rev-parse --short HEAD'
            }
        }

        stage('Verification de Python') {
            steps {
                bat '''
                    "C:/Users/Anne/AppData/Local/Python/pythoncore-3.15-64/python.exe" --version
                '''
            }
        }

        stage('Installation des dependances') {
            steps {
                bat '''
                    if not exist .venv\\Scripts\\python.exe (
                        "C:/Users/Anne/AppData/Local/Python/pythoncore-3.15-64/python.exe" -m venv .venv
                    )

                    .venv\\Scripts\\python.exe -m pip install --upgrade pip

                    .venv\\Scripts\\python.exe -m pip install -r requirements.txt
                '''
            }
        }

        stage('Nettoyage des navigateurs') {
            steps {
                bat(returnStatus: true, script: 'taskkill /F /IM firefox.exe /T')
                bat(returnStatus: true, script: 'taskkill /F /IM geckodriver.exe /T')
            }
        }

        stage('Reinitialisation de Juice Shop') {
            steps {
                bat(returnStatus: true, script: 'docker rm -f juiceshop')
                bat 'docker run -d -p 127.0.0.1:3000:3000 --name juiceshop bkimminich/juice-shop'
            }
        }

        stage('Attente de Juice Shop') {
            steps {
                powershell '''
                    $ok = $false
                    for ($i = 0; $i -lt 36; $i++) {
                        try {
                            Invoke-WebRequest -Uri "http://localhost:3000" -UseBasicParsing -TimeoutSec 5 | Out-Null
                            $ok = $true
                            break
                        }
                        catch {
                            Start-Sleep -Seconds 5
                        }
                    }
                    if (-not $ok) {
                        Write-Error "Juice Shop est inaccessible."
                        exit 1
                    }
                    Write-Host "Juice Shop est accessible."
                '''
            }
        }

        stage('Execution des tests Robot Framework') {
            steps {
                catchError(buildResult: 'UNSTABLE', stageResult: 'FAILURE') {
                    bat '''
                        if not exist results mkdir results

                        set MOZ_HEADLESS=1

                        .venv\\Scripts\\python.exe -m robot --outputdir results tests\\
                    '''
                }
            }
        }
    }

    post {
        always {
            script {
                if (fileExists('results/output.xml')) {
                    robot(
                        outputPath: 'results',
                        outputFileName: 'output.xml',
                        reportFileName: 'report.html',
                        logFileName: 'log.html',
                        passThreshold: 90.0,
                        unstableThreshold: 50.0
                    )
                }
            }

            archiveArtifacts(
                artifacts: 'results/**',
                allowEmptyArchive: true
            )

            bat(returnStatus: true, script: 'taskkill /F /IM firefox.exe /T')
            bat(returnStatus: true, script: 'taskkill /F /IM geckodriver.exe /T')
        }
    }
}