#include 'totvs.ch'

/*/{Protheus.doc} User Function MA030TOK
    Ponto de entrada na validacao do cadastro do cliente. 
    @type  User Function
    @author Klaus Wolfgram
    @since 08/10/2020
    @version 1.0
    @return lret, Logical, Indica se a inclusao sera permitida ou nao
    /*/
User Function MA030TOK

    Local lret := .T.

    IF INCLUI
        lret := vCodigo()
    EndIF    
    
Return lret

Static Function vCodigo

    Local cCodigo   := M->A1_COD
    Local cLojaCli  := M->A1_LOJA
    Local aArea     := SA1->(getArea())

    IF SA1->(dbSetOrder(1),dbSeek(xFilial("SA1")+cCodigo+cLojaCli))

        IF cLojaCli = '01'

            cCodigo     := getCod()
            M->A1_COD   := cCodigo
            MsgInfo('O codigo informado neste cadastro ja foi utilizado.' + CRLF + 'Novo codigo: ' + cCodigo)
            Return .T.

        Else

            MsgAlert('A loja ' + cLojaCli + ' para esse cliente ja foi utilizada anteriormente. Informe nova loja ou cancele a inclusao')
            Return .F.

        EndIF

    EndIF

    Restarea(aArea)

Return .T.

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
