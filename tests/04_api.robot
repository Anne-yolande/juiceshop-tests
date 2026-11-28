*** Settings ***
Library    RequestsLibrary

*** Variables ***
${API}    http://localhost:3000

*** Test Cases ***
TC-API-01 Connexion valide par l'API
    ${corps}=    Create Dictionary    email=testeur1@example.com    password=Test@12345
    ${rep}=      POST    ${API}/rest/user/login    json=${corps}
    Status Should Be    200    ${rep}
    Should Contain    ${rep.text}    token

TC-API-02 Connexion invalide par l'API
    ${corps}=    Create Dictionary    email=testeur1@example.com    password=MauvaisMdp1
    ${rep}=      POST    ${API}/rest/user/login    json=${corps}    expected_status=anything
    Status Should Be    401    ${rep}

TC-API-03 Recherche de produits par l'API
    ${rep}=    GET    url=${API}/rest/products/search    params=q=apple
    Status Should Be    200    ${rep}
    Should Contain    ${rep.text}    Apple