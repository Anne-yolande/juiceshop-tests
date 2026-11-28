*** Settings ***
Library    SeleniumLibrary

*** Variables ***
${URL}         http://localhost:3000
${BROWSER}     firefox
${EMAIL}       testeur1@example.com
${PASSWORD}    Test@12345
${REPONSE}     Bleu

*** Keywords ***

Ouvrir Juice Shop
    [Arguments]    ${chemin}=
    ${options}=    Evaluate    __import__('selenium.webdriver', fromlist=['FirefoxOptions']).FirefoxOptions()
    Call Method    ${options}    add_argument    -headless
    Open Browser    ${URL}/#/${chemin}    ${BROWSER}    options=${options}
    Maximize Browser Window
    Set Window Size    1920    1080
    Fermer Les Bannieres


Fermer Les Bannieres
    ${ok}=    Run Keyword And Return Status    Wait Until Element Is Visible    css:button[aria-label="Close Welcome Banner"]    10s
    IF    ${ok}    Click Button    css:button[aria-label="Close Welcome Banner"]
    ${ok}=    Run Keyword And Return Status    Wait Until Element Is Visible    css:a[aria-label="dismiss cookie message"]    5s
    IF    ${ok}    Click Element    css:a[aria-label="dismiss cookie message"]

Se Connecter
    Ouvrir Juice Shop    login
    Input Text    id:email    ${EMAIL}
    Input Password    id:password    ${PASSWORD}
    Click Button    id:loginButton
    Wait Until Location Does Not Contain    /login    10s

Choisir Question Securite
    Wait Until Element Is Visible    id:securityQuestionControl    10s
    Set Focus To Element    id:securityQuestionControl
    Press Keys    None    ENTER
    Wait Until Element Is Visible    css:mat-option    10s
    Execute Javascript    document.querySelector('mat-option').click()


Cliquer Sans Blocage
    [Arguments]    ${id}
    Wait Until Element Is Enabled    id:${id}    10s
    Execute Javascript    document.getElementById('${id}').click()
