
pipeline {
    agent any

    options {
        timestamps()
        skipDefaultCheckout(true)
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
                bat 'where python'
                bat 'python --version'
            }
        }

        stage('Installation des dependances') {
            steps {
                bat '''
                    if not exist .venv\\Scripts\\python.exe python -m venv .venv

                    .venv\\Scripts\\python.exe -m pip install --upgrade pip

                    if exist requirements.txt (
                        .venv\\Scripts\\python.exe -m pip install -r requirements.txt
                    ) else (
                        .venv\\Scripts\\python.exe -m pip install robotframework robotframework-seleniumlibrary robotframework-requests
                    )
                '''
            }
        }

        stage('Verification de Juice Shop') {
            steps {
                powershell '''
                    $ErrorActionPreference = "Stop"

                    try {
                        $response = Invoke-WebRequest `
                            -Uri "http://localhost:3000" `
                            -UseBasicParsing `
                            -TimeoutSec 10

                        Write-Host "Juice Shop est accessible."
                        Write-Host "HTTP Status : $($response.StatusCode)"
                    }
                    catch {
                        Write-Error "Juice Shop est inaccessible sur le port 3000."
                        exit 1
                    }
                '''
            }
        }

        stage('Execution des tests Robot Framework') {
            steps {
                bat '''
                    if not exist results mkdir results

                    set MOZ_HEADLESS=1

                    .venv\\Scripts\\python.exe -m robot --outputdir results tests\\
                '''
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
                        logFileName: 'log.html'
                    )
                } else {
                    echo 'Aucun fichier output.xml genere.'
                }
            }

            archiveArtifacts(
                artifacts: 'results/**',
                allowEmptyArchive: true
            )
        }
    }
}
