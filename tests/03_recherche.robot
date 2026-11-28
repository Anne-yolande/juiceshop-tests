*** Settings ***
Resource         ../resources/common.resource
Test Teardown    Close All Browsers

*** Test Cases ***
TC-PRD-02 Recherche avec un mot present
    Ouvrir Juice Shop    search?q=apple
    Wait Until Element Is Visible    css:mat-card    10s
    Page Should Contain    Apple