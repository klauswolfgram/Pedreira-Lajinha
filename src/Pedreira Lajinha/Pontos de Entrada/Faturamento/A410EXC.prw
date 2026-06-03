#include 'totvs.ch'

/*/{Protheus.doc} A410EXC
    Ponto de entrada na exclusao do pedido de vendas. Indica se o pedido pode ou nao ser excluido.
    @type  User Function 
    @author Klaus Wolfgram
    @since 22/07/2022
    @version 1.0
    /*/
User Function A410EXC()

    IF .not. fnVldPes()
        return .F.
    EndIF    
    
Return 

/*/{Protheus.doc} fnVldPes
    Valida se o pedido foi gerado por uma operacao de pesagem e permiti a exclusao apenas se o usuario estiver na tela de pesagem.
    @type  Static Function
    @author Klaus Wolfgram
    @since 22/07/2022
    @version 1.0
/*/
Static Function fnVldPes()

    Local cAliasSQL := getNextAlias()
    Local cPesagem  := ''

    BeginSQL alias cAliasSQL
        SELECT * FROM %Table:SZ3% SZ3
        WHERE SZ3.%notdel%
        AND Z3_FILIAL = %EXp:xFilial("SZ3")%
        AND Z3_PEDIDO = %Exp:M->C5_NUM%
    EndSQL

    (cAliasSQL)->(dbEval({|| cPesagem := Z3_CODIGO}),dbCloseArea())

    IF empty(cPesagem)
        return .T.'
    EndIF
    
    IF .not. isInCallStack('U_APPFT003')
        msgStop('ESSE PEDIDO FOI GERADO PELO REGISTRO DE PESAGEM NR ' + cPesagem + ". A EXCLUSAO DEVE SER FEITA A PARTIR DA TELA DE PESAGEM",'[ERRO]')
        return .F.
    EndIF        '
    
Return .T.
