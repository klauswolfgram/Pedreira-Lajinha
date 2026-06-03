#include 'totvs.ch'

/*/
{Protheus.doc} APPG002
Funcao para acionamento via gatilho para preenchimento de codigo e loja de clientes.
Deve ser acionado a partir do campo de cgc do client. Faz uma consulta pela raiz do cnpj
@type  User Function
@author Klaus Wolfgram
@since 23/09/2020
@version 1.0
/*/

User Function APPG002

    Local cCodigo   := ''
    Local cLoja     := ''
    Local cCgc      := ''
    Local cAliasSQL := ''
    Local cWhere    := ''

    IF Type('_cAppg02lj') <> 'C'
        Public _cAppg02lj := '01'
    EndIF    

    IF M->A1_PESSOA = 'F'
        cCodigo := getSxeNum('SA1','A1_COD')
        _cAppg02lj := '01'
        Return cCodigo
    EndIF    

    IF Empty(M->A1_CGC)
        _cAppg02lj := '01'
        Return cCodigo 
    EndIF

    cCgc      := Substr(StrTran(StrTran(StrTran(M->A1_CGC,'.',''),'-',''),'/',''),1,8)
    cWhere    := "A1_CGC LIKE '" + cCgc + "%'"
    cWhere    := "%" + cWhere + "%"

    cAliasSQL := getNextAlias()     

    BeginSQL Alias cAliasSQL
        SELECT TOP 1 A1_COD, A1_LOJA 
        FROM %Table:SA1% SA1 
        WHERE SA1.%notdel% 
        AND A1_FILIAL = %Exp:xFilial("SA1")% 
        AND %Exp:cWhere%
        ORDER BY A1_COD DESC, A1_LOJA DESC
    EndSQL

//  (cAliasSQL)->(dbEval({|| cCodigo := A1_COD, cLoja := A1_LOJA}),dbCloseArea())

    While (cAliasSQL)->(.Not. eof())
        cCodigo := (cAliasSQL)->A1_COD
        cLoja := (cAliasSQL)->A1_LOJA
        (cAliasSQL)->(dbSkip())
    Enddo

    IF Empty(cCodigo)
//      cCodigo := getSxeNum('SA1','A1_COD')
        cCodigo := getCod()
        _cAppg02lj := '01'
        Return cCodigo
    EndIF

    cLoja := Soma1(cLoja)
    _cAppg02lj := cLoja     
    
Return cCodigo

Static Function getCod

    Local cAliasSQL := getNextAlias()
    Local cCodigo   := '0'

    BeginSQL Alias cAliasSQL
        SELECT IsNull(Max(A1_COD),'000000') A1_COD
        FROM %Table:SA1% SA1
        WHERE SA1.%notdel%
        AND A1_FILIAL = %Exp:xFilial('SA1')%
		AND SUBSTRING(A1_COD,1,1) BETWEEN '0' AND '9'
    EndSQL

    (cAliasSQL)->(dbEval({|| cCodigo := A1_COD}))

    cCodigo := StrZero(Val(cCodigo) + 1,TamSX3('A1_COD')[1])

Return cCodigo
