#include 'totvs.ch'

/*/{Protheus.doc} User Function FA060QRY
Ponto de entrada para edicao da query para consulta de titulos para montagem do bordero de titulos de contas a receber.
@type  user Function
@author Klaus Wolfgram
@since 14/01/2020
@version 1.0
@return cQuery, character, condicao a ser adicionada a consulta SQL
/*/

User Function _FA060QRY

    Local cSQL := "( E1_PORTADO = '" + cPort060 + "' OR E1_PORTADO = '   ' )"

    IF Substr(cPort060,1,1) $ '0/1/2/3/4/5/6/7/8/9'
        cSQL := "( E1_PORTADO = '" + cPort060 + "')"
    Else
        Return Nil
    EndIF          
    
Return cSQL
