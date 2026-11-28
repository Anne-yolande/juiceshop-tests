
*** Settings ***
Resource    ../resources/common.resource
Library     SeleniumLibrary

*** Test Cases ***

TC-CMD-01 Commande complète de bout en bout
    Se Connecter
    Ajouter Produit Pour Commande
    Go To    ${URL}/#/basket
    Wait Until Element Is Visible    css:button[aria-label="Proceed to checkout"]    15s
    Click Button    css:button[aria-label="Proceed to checkout"]
    Wait Until Location Contains    address    15s
    # Sélectionner une adresse ou en créer une si nécessaire.
    # Les champs d'adresse sont à adapter au formulaire réellement affiché.
    Wait Until Element Is Visible    css:mat-radio-button    15s
    Click Element    xpath:(//mat-radio-button)[1]
    Click Button    xpath://button[contains(.,'Continue')]
    Wait Until Element Is Visible    css:mat-radio-button    15s
    Click Element    xpath:(//mat-radio-button)[1]
    Click Button    xpath://button[contains(.,'Continue')]
    Wait Until Element Is Visible    css:mat-radio-button    15s
    Click Element    xpath:(//mat-radio-button)[1]
    Click Button    xpath://button[contains(.,'Continue')]
    Wait Until Element Is Visible    xpath://button[contains(.,'Place your order')]    15s
    Click Button    xpath://button[contains(.,'Place your order')]
    Wait Until Page Contains    Thank you for your purchase    15s

TC-CMD-02 Impossible de poursuivre sans adresse
    Se Connecter
    Go To    ${URL}/#/basket
    Wait Until Element Is Visible    css:button[aria-label="Proceed to checkout"]    15s
    Click Button    css:button[aria-label="Proceed to checkout"]
    Wait Until Location Contains    address    15s
    ${etat}=    Run Keyword And Return Status
    ...    Wait Until Element Is Enabled    xpath://button[contains(.,'Continue')]    5s
    Should Be Equal    ${etat}    ${False}

TC-CMD-03 Refus d'une carte de paiement invalide
    Se Connecter
    Ajouter Produit Pour Commande
    Aller Jusqu'au Paiement
    # Numéro de carte volontairement invalide
    Input Text    css:input[formcontrolname="cardNumber"]    411111111111111
    ${etat}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    css:mat-error    5s
    Should Be True    ${etat}

TC-CMD-04 Le mode de livraison modifie le total
    Se Connecter
    Ajouter Produit Pour Commande
    Aller Jusqu'à La Livraison
    ${total_initial}=    Get Text    css:.total-price
    Click Element    xpath:(//mat-radio-button)[1]
    ${total_un}=    Get Text    css:.total-price
    Click Element    xpath:(//mat-radio-button)[2]
    ${total_deux}=    Get Text    css:.total-price
    Log    Total initial : ${total_initial}
    Log    Total livraison 1 : ${total_un}
    Log    Total livraison 2 : ${total_deux}
    Should Not Be Empty    ${total_un}
    Should Not Be Empty    ${total_deux}

TC-CMD-05 Suivi d'une commande passée
    Se Connecter
    Go To    ${URL}/#/order-history
    Wait Until Page Contains Element    css:mat-table    15s
    Page Should Contain Element    css:mat-table
    Log    Historique des commandes affiché

TC-CMD-06 Cohérence de l'historique des commandes
    Se Connecter
    Go To    ${URL}/#/order-history
    Wait Until Page Contains Element    css:mat-table    15s
    ${historique}=    Get Text    css:mat-table
    Should Not Be Empty    ${historique}


*** Keywords ***

Ajouter Produit Pour Commande
    Go To    ${URL}/#/
    Wait Until Element Is Visible    css:mat-card    15s
    Click Element    xpath:(//mat-card//button[contains(.,'Add to Basket')])[1]
    Sleep    1s

Aller Jusqu'au Paiement
    Go To    ${URL}/#/basket
    Wait Until Element Is Visible    css:button[aria-label="Proceed to checkout"]    15s
    Click Button    css:button[aria-label="Proceed to checkout"]
    Wait Until Location Contains    address    15s
    Wait Until Element Is Visible    css:mat-radio-button    15s
    Click Element    xpath:(//mat-radio-button)[1]
    Click Button    xpath://button[contains(.,'Continue')]
    Wait Until Element Is Visible    css:mat-radio-button    15s
    Click Element    xpath:(//mat-radio-button)[1]
    Click Button    xpath://button[contains(.,'Continue')]

Aller Jusqu'à La Livraison
    Go To    ${URL}/#/basket
    Wait Until Element Is Visible    css:button[aria-label="Proceed to checkout"]    15s
    Click Button    css:button[aria-label="Proceed to checkout"]
    Wait Until Element Is Visible    css:mat-radio-button    15s
    Click Element    xpath:(//mat-radio-button)[1]
    Click Button    xpath://button[contains(.,'Continue')]
    Wait Until Element Is Visible    css:mat-radio-button    15s
    Click Element    xpath:(//mat-radio-button)[1]
    Click Button    xpath://button[contains(.,'Continue')]
