#include 'totvs.ch'

/*/{Protheus.doc} User Function APPG013
    Funcao para retornar o ultimo numero da geracao de boletos pela rotina de liquidacao contas a receber.
    @type  User Function
    @author Klaus Wolfgram
    @since 28/01/2021
    @version 1.0
    /*/
User Function APPG013

    Local cAliasSQL := GetNextAlias()
    Local cSQL := ''
    Local cNumero := strZero(1,9)

    BeginSQL Alias cAliasSQL
        SELECT IsNull(Max(E1_NUM),'0') E1_NUM
        FROM %Table:SE1% SE1
        WHERE SE1.%notdel%
        AND E1_FILIAL = %Exp:xFilial('SE1')%
        AND E1_TIPO = 'BOL'
        AND E1_NUM BETWEEN '000000' AND '999999'
        AND LEN(LTRIM(RTRIM(E1_NUM))) = 6
    EndSQL

    cSQL := getlastquery()[2]
    
    (cAliasSQL)->(dbEval({|| cNumero := allTrim(E1_NUM)}),dbClosearea())

    cNumero := soma1(cNumero)
    
Return cNumero
