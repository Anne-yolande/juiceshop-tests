*** Settings ***
Resource         ../resources/common.resource
Test Teardown    Close All Browsers

*** Test Cases ***
TC-AUT-03 Connexion refusee avec mauvais mot de passe
    Ouvrir Juice Shop    login
    Input Text        id:email    ${EMAIL}
    Input Password    id:password    MauvaisMdp1
    Click Button      id:loginButton
    Wait Until Page Contains    Invalid email or password    10s

TC-AUT-04 Connexion refusee avec e-mail inexistant
    Ouvrir Juice Shop    login
    Input Text        id:email    inconnu999@example.com
    Input Password    id:password    ${PASSWORD}
    Click Button      id:loginButton
    Wait Until Page Contains    Invalid email or password    10s

TC-AUT-07 Inscription avec e-mail invalide
    Ouvrir Juice Shop    register
    Input Password    id:passwordControl    ${PASSWORD}
    Input Password    id:repeatPasswordControl    ${PASSWORD}
    FOR    ${mail}    IN    testeur1example.com    testeur1@    @example.com    testeur 1@example.com
        Input Text    id:emailControl    ${mail}
        Element Should Be Disabled    id:registerButton
        Clear Element Text    id:emailControl
    END
TC-AUT-05 Mot de passe limite basse 4 et 5 caracteres
    Ouvrir Juice Shop    register
    Input Text        id:emailControl    limite5@example.com
    Input Password    id:passwordControl    Ab1!
    Input Password    id:repeatPasswordControl    Ab1!
    Click Element     css:mat-select
    Wait Until Element Is Visible    css:mat-option    5s
    Click Element     xpath:(//mat-option)[1]
    Input Text        id:securityAnswerControl    ${REPONSE}
    Element Should Be Disabled    id:registerButton
    Clear Element Text    id:passwordControl
    Clear Element Text    id:repeatPasswordControl
    Input Password    id:passwordControl    Ab1!x
    Input Password    id:repeatPasswordControl    Ab1!x
    Element Should Be Enabled    id:registerButton


TC-AUT-08 Inscription avec e-mail deja utilise
    Ouvrir Juice Shop    register

    # Attendre la disparition d'une ancienne notification
    ${snack_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    css:.mat-mdc-snack-bar-label

    IF    ${snack_visible}
        Wait Until Element Is Not Visible
        ...    css:.mat-mdc-snack-bar-label
        ...    timeout=15s
    END

    Input Text        id:emailControl    ${EMAIL}
    Input Password    id:passwordControl    ${PASSWORD}
    Input Password    id:repeatPasswordControl    ${PASSWORD}
    Choisir Question Securite
    Input Text        id:securityAnswerControl    ${REPONSE}

    # Vérifier que le bouton est accessible
    Wait Until Element Is Enabled    id:registerButton    10s
    Wait Until Element Is Not Visible
    ...    css:.mat-mdc-snack-bar-label
    ...    timeout=15s

    Click Button    id:registerButton

    Wait Until Page Contains    Email must be unique    10s
