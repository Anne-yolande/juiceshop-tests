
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
                    }
                    catch {
                        Write-Error "Juice Shop est inaccessible."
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
                }
            }

            archiveArtifacts(
                artifacts: 'results/**',
                allowEmptyArchive: true
            )
        }
    }
}
