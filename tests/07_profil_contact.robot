
*** Settings ***
Resource    ../resources/common.resource
Library     SeleniumLibrary

*** Test Cases ***

TC-PRF-01 Envoi d'un message via le formulaire de contact
    Ouvrir Juice Shop    contact
    Wait Until Element Is Visible    id:comment    15s
    Input Text    id:comment    Très bon site
    # Le CAPTCHA est dynamique : il faut lire la question affichée.
    ${captcha}=    Get Text    id:captcha
    Log    Question CAPTCHA : ${captcha}
    # Saisir manuellement ou automatiser le calcul selon le texte affiché.
    Capture Page Screenshot

TC-PRF-02 Longueur du commentaire 160 et 161 caractères
    Ouvrir Juice Shop    contact
    ${texte160}=    Evaluate    'a' * 160
    Input Text    id:comment    ${texte160}
    ${longueur160}=    Get Element Attribute    id:comment    value
    Should Be Equal As Integers    ${longueur160.__len__()}    160
    Clear Element Text    id:comment
    ${texte161}=    Evaluate    'a' * 161
    Input Text    id:comment    ${texte161}
    ${longueur161}=    Get Element Attribute    id:comment    value
    Should Be Equal As Integers    ${longueur161.__len__()}    161
    Capture Page Screenshot

TC-PRF-03 Envoi impossible sans note ou CAPTCHA
    Ouvrir Juice Shop    contact
    Wait Until Element Is Visible    id:comment    15s
    Input Text    id:comment    Test
    Element Should Be Disabled    id:submitButton
    Capture Page Screenshot

TC-PRF-04 Ajout d'un avis sur un produit
    Se Connecter
    Go To    ${URL}/#/
    Wait Until Element Is Visible    css:mat-card    15s
    Click Element    xpath:(//mat-card)[1]
    Sleep    2s
    Capture Page Screenshot
    # Le champ d'avis et le bouton Submit sont à identifier
    # dans le détail du produit de ta version de Juice Shop.

TC-PRF-05 Consultation du profil utilisateur
    Se Connecter
    Go To    ${URL}/#/profile
    Wait Until Page Contains    ${EMAIL}    15s
    Page Should Contain    ${EMAIL}
    Log    Profil du compte connecté affiché
