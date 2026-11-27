*** Settings ***
Library    SeleniumLibrary

*** Variables ***
${URL}        http://localhost:3000
${BROWSER}    firefox

*** Test Cases ***
Ouvrir Juice Shop
    Open Browser    ${URL}    ${BROWSER}
    Maximize Browser Window
    Sleep    3s
    ${titre}=    Get Title
    Should Contain    ${titre}    OWASP
    [Teardown]    Close Browser

Connexion avec mauvais mot de passe
    Open Browser    ${URL}/#/login    ${BROWSER}
    Maximize Browser Window
    Wait Until Element Is Visible    css:button[aria-label="Close Welcome Banner"]    10s
    Click Button    css:button[aria-label="Close Welcome Banner"]
    Click Element    css:a[aria-label="dismiss cookie message"]
    Input Text    id:email    test@test.com
    Input Text    id:password    mauvaisMDP
    Click Button    id:loginButton
    Wait Until Page Contains    Invalid email or password    10s
    [Teardown]    Close Browser