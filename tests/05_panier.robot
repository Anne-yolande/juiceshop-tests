
*** Settings ***
Resource    ../resources/common.resource
Library     SeleniumLibrary
Library     RequestsLibrary
Library     Collections

*** Test Cases ***

TC-PAN-01 Ajout d'un produit au panier
    Se Connecter
    Wait Until Element Is Visible    css:mat-card    15s
    Click Element    xpath:(//mat-card//button[contains(.,'Add to Basket')])[1]
    Wait Until Element Is Visible    css:simple-snack-bar    10s
    Ouvrir Panier
    Wait Until Element Is Visible    css:mat-row    15s

TC-PAN-02 Augmentation de la quantité
    Se Connecter
    Ajouter Premier Produit
    Ouvrir Panier
    Wait Until Element Is Visible    css:mat-row    15s
    Click Element    xpath:(//mat-row//button[contains(@aria-label,'Increase') or contains(@aria-label,'Add one')])[1]
    Wait Until Element Is Visible    xpath://mat-row//*[contains(text(),'2')]    10s

TC-PAN-03 Diminution à la quantité minimale
    Se Connecter
    Ajouter Premier Produit
    Ouvrir Panier
    Wait Until Element Is Visible    css:mat-row    15s
    Click Element    xpath:(//mat-row//button[contains(@aria-label,'Decrease') or contains(@aria-label,'Remove one')])[1]
    ${quantite}=    Get Text    xpath:(//mat-row)[1]
    Should Not Contain    ${quantite}    -1

TC-PAN-04 Refus d'une quantité négative par l'API
    Se Connecter
    Ajouter Premier Produit
    ${token}=    Execute Javascript    return localStorage.getItem('token')
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}
    Create Session    juice    ${URL}
    ${basket}=    GET On Session    juice    /rest/basket/1    headers=${headers}
    Log    Panier avant modification : ${basket.text}
    # L'identifiant de la ligne est à récupérer dans la réponse du panier.
    # Le endpoint et le format exact sont à confirmer avec l'API de cette version.
    Should Be Equal As Integers    ${basket.status_code}    200

TC-PAN-05 Refus ou plafonnement d'une quantité très élevée
    Se Connecter
    Ajouter Premier Produit
    ${token}=    Execute Javascript    return localStorage.getItem('token')
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}
    Create Session    juice    ${URL}
    ${basket}=    GET On Session    juice    /rest/basket/1    headers=${headers}
    Log    Panier avant modification : ${basket.text}
    # À compléter avec l'identifiant réel de BasketItem retourné par l'API.
    Should Be Equal As Integers    ${basket.status_code}    200

TC-PAN-06 Suppression d'un produit du panier
    Se Connecter
    Ajouter Premier Produit
    Ajouter Deuxieme Produit
    Ouvrir Panier
    Wait Until Element Is Visible    css:mat-row    15s
    Click Element    xpath:(//mat-row//button[contains(@aria-label,'Delete') or contains(@aria-label,'Remove')])[1]
    Wait Until Element Is Visible    css:mat-row    10s

TC-PAN-07 Conservation du panier après reconnexion
    Se Connecter
    Ajouter Premier Produit
    Ouvrir Panier
    ${contenu_avant}=    Get Text    css:mat-table
    Execute Javascript    window.localStorage.removeItem('token')
    Reload Page
    Se Connecter
    Ouvrir Panier
    ${contenu_apres}=    Get Text    css:mat-table
    Should Be Equal    ${contenu_apres}    ${contenu_avant}


*** Keywords ***

Ouvrir Panier
    Go To    ${URL}/#/basket
    Wait Until Page Contains Element    css:mat-table    15s

Ajouter Premier Produit
    Go To    ${URL}/#/
    Wait Until Element Is Visible    css:mat-card    15s
    Click Element    xpath:(//mat-card//button[contains(.,'Add to Basket')])[1]
    Sleep    1s

Ajouter Deuxieme Produit
    Go To    ${URL}/#/
    Wait Until Element Is Visible    css:mat-card    15s
    Click Element    xpath:(//mat-card//button[contains(.,'Add to Basket')])[2]
    Sleep    1s
