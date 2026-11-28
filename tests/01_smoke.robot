*** Settings ***
Resource         ../resources/common.resource
Test Teardown    Close All Browsers


*** Test Cases ***
TC-AUT-02 Inscription avec informations valides
    Ouvrir Juice Shop    register
    Input Text        id:emailControl    ${EMAIL}
    Input Password    id:passwordControl    ${PASSWORD}
    Input Password    id:repeatPasswordControl    ${PASSWORD}
    Choisir Question Securite
    Input Text        id:securityAnswerControl    ${REPONSE}
    Cliquer Sans Blocage     registerButton
    Wait Until Element Is Visible    id:loginButton    15s

TC-AUT-01 Connexion avec identifiants valides
    Se Connecter
    ${adresse}=    Get Location
    Should Not Contain    ${adresse}    /login
TC-PRD-01 Affichage du catalogue a l'accueil
    Ouvrir Juice Shop
    Wait Until Element Is Visible    css:mat-card    10s
    Page Should Contain Element    css:button[aria-label="Add to Basket"]

TC-PAN-01 Ajout d'un produit au panier
    Se Connecter
    Go To    ${URL}/#/search
    Wait Until Element Is Visible    css:button[aria-label="Add to Basket"]    10s
    Click Button    css:button[aria-label="Add to Basket"]
    Go To    ${URL}/#/basket
    Wait Until Element Is Visible    css:mat-card    15s