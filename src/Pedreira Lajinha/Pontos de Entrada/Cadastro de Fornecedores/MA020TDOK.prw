#include 'totvs.ch'

/*/{Protheus.doc} User Function MA020TDOK
    Ponto de entrada para validacao de inclusao/alteracao do cadastro de fornecedores
    @type  User Function
    @author Klaus Wolfgram
    @since 08/10/2020
    @version 1.0
    @return lret, Logical, Confirma ou nao a gravacao do cadastro
    /*/
User Function MA020TDOK

    Local lret := .T.

    IF Type('INCLUI') <> 'L'
        INCLUI := .T.
    EndIF    

    IF INCLUI
        lret := vCodigo()
    EndIF   
    
Return lret'

Static Function vCodigo

    Local lret      := .T.
    Local cCodigo   := M->A2_COD
    Local cLojaFor  := M->A2_LOJA
    Local aArea     := SA2->(getArea())

    IF SA2->(dbSetOrder(1),dbSeek(xFilial("SA2")+cCodigo+cLojaFor))

        IF cLojaFor = '01'

            cCodigo     := getCod()
            M->A2_COD   := cCodigo
            MsgInfo('O codigo informado neste cadastro ja foi utilizado.' + CRLF + 'Novo codigo: ' + cCodigo)
            Return .T.

        Else

            MsgAlert('A loja ' + cLojaFor + ' para este fornecedor ja foi utilizada anteriormente. Informe nova loja ou cancele a inclusao.')
            Return .F.

        EndIF

    EndIF
    
    restarea(aArea)

Return lret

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
