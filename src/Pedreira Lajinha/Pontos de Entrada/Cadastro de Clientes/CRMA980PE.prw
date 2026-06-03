#include 'totvs.ch'

/*/{Protheus.doc} User Function CRMA980
    Ponto de entrada no cadastro de clientes padrao MVC.
    @type  User Function
    @author Klaus Wolfgram
    @since 08/10/2020
    @version 1.0
    /*/
User Function CRMA980
    
    Local aParam    := PARAMIXB
    Local oObj      := IF(ValType(aParam) = 'A',aParam[1],Nil)
    Local cIdPonto  := IF(ValType(aParam) = 'A',AllTrim(aParam[2]),'')
    Local cIdModel  := IF(ValType(aParam) = 'A',AllTrim(aParam[3]),'')
    Local xRet      := .T.

    Conout('CRMA980 -> ' + Time() + ' - Model: ' + cIdModel + ' - Ponto: ' + cIdPonto)

    IF ValType(oObj) <> 'O'

    EndIF

    IF cIdPonto = 'MODELVLDACTIVE'
        xRet        := .T.
    EndIF    

Return xRet
