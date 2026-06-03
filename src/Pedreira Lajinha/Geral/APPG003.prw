#include 'totvs.ch'

/*/
{Protheus.doc} APPG003
Funcao para acionamento via gatilho para preenchimento de codigo e loja de fornecedor.
Deve ser acionado a partir do campo de cgc do fornecedor. Faz uma consulta pela raiz do cnpj
@type  User Function
@author Klaus Wolfgram
@since 23/09/2020
@version 1.0
/*/

User Function APPG003

    Local cCodigo   := ''
    Local cLoja     := ''
    Local cCgc      := ''
    Local cAliasSQL := ''
    Local cWhere    := ''

    IF Type('_cAppg03lj') <> 'C'
        Public _cAppg03lj := '01'
    EndIF    

    IF M->A2_TIPO = 'F' .Or. M->A2_TIPO = 'X'
        cCodigo := getCod()
        _cAppg03lj := '01'
        Return cCodigo
    EndIF    

    IF Empty(M->A2_CGC)
        _cAppg03lj := '01'
        Return cCodigo 
    EndIF

    cCgc      := Substr(StrTran(StrTran(StrTran(M->A2_CGC,'.',''),'-',''),'/',''),1,8)
    cWhere    := "A2_CGC LIKE '" + cCgc + "%'"
    cWhere    := "%" + cWhere + "%"

    cAliasSQL := getNextAlias()     

    BeginSQL Alias cAliasSQL
        SELECT TOP 1 A2_COD, A2_LOJA 
        FROM %Table:SA2% SA2 
        WHERE SA2.%notdel% 
        AND A2_FILIAL = %Exp:xFilial("SA2")% 
        AND %Exp:cWhere%
        ORDER BY A2_COD DESC, A2_LOJA DESC
    EndSQL

    (cAliasSQL)->(dbEval({|| cCodigo := A2_COD, cLoja := A2_LOJA}))

    IF Empty(cCodigo)
//      cCodigo := getSxeNum('SA2','A2_COD')
        cCodigo := getCod()
        _cAppg03lj := '01'
        Return cCodigo
    EndIF

    cLoja := Soma1(cLoja)
    _cAppg03lj := cLoja     
    
Return cCodigo

Static Function getCod

    Local cAliasSQL := getNextAlias()
    Local cCodigo   := '0'

    BeginSQL Alias cAliasSQL
        SELECT IsNull(Max(A2_COD),'000000') A2_COD
        FROM %Table:SA2% SA2
        WHERE SA2.%notdel%
        AND A2_FILIAL = %Exp:xFilial('SA2')%
        AND SUBSTRING(A2_COD,1,1) BETWEEN '0' AND '9'
    EndSQL

    (cAliasSQL)->(dbEval({|| cCodigo := A2_COD}))

    cCodigo := StrZero(Val(cCodigo) + 1,TamSX3('A2_COD')[1])

Return cCodigo
