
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

            if exist requirements.txt (
                .venv\\Scripts\\python.exe -m pip install -r requirements.txt
            ) else (
                .venv\\Scripts\\python.exe -m pip install robotframework robotframework-seleniumlibrary robotframework-requests
            )
        '''
    }
}
