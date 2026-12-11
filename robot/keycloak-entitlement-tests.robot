*** Settings ***

Library          RequestsLibrary
Variables        /__w/teapot/teapot/robot/variables.py

*** Test Cases ***

# required_entitlements is set to an entitlement none of the test users hold:
# valid tokens are denied, missing or invalid tokens still get 401.

GET USER1 WITHOUT REQUIRED ENTITLEMENT
    ${RESPONSE}=    GET    ${DEFAULT_AREA}    headers=${HEADER1}     expected_status=403

PUT REQUEST USER2 WITHOUT REQUIRED ENTITLEMENT
    ${RESPONSE}=    PUT    ${DEFAULT_AREA}/TestFile    data=${DATA}    headers=${HEADER2}      expected_status=403

GET NO TOKEN REQUIRED ENTITLEMENT
    ${RESPONSE}=    GET    ${DEFAULT_AREA}                           expected_status=401

GET INVALID TOKEN REQUIRED ENTITLEMENT
    ${RESPONSE}=    GET    ${DEFAULT_AREA}    headers=${HEADER0}     expected_status=401
