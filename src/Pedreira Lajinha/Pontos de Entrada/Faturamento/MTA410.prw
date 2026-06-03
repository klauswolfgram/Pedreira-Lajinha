#include 'totvs.ch'

/*/{Protheus.doc} User Function MT410TOK
    Ponto de entrada para validacao do pedido de vendas.
    @type  User Function
    @author Klaus Wolfgram
    @since 29/10/2020
    @version 1.0
    /*/

User Function MTA410

    Local lret := .T.
    Local x
    Local nQtd

    //-- Liberacao dos itens do pedido de vendas
    IF INCLUI .Or. ALTERA

        IF type('_lLibQtd') == 'L'
            IF .not. _lLibQtd
                return lret
            EndIF    
        EndIF

        IF .not. fwAlertYesNo('Liberar todos os itens do pedido de vendas?')
            Return lret
        EndIF

        For x := 1 To Len(aCols)

            //-- Se inclusao, libera todos os itens
            IF INCLUI
                nQtd := GDFieldGet('C6_QTDVEN',x)
            Else //-- Se Alteracao, libera o saldo a liberar
                nQtd := GDFieldGet('C6_SLDALIB',x)
            EndIF    

            //-- Na alteracao, verifica se o item ja existe no banco de dados e se a quantidade a entregar eh superior ao saldo a liberar
            //-- e libera a quantidade a entregar, caso o produto do item no banco seja o mesmo do item na tela.
            IF ALTERA
                aAreaSC6 := SC6->(getArea())
                IF SC6->(dbSetOrder(1),dbSeek(xFilial('SC6')+M->C5_NUM+GDFieldGet('C6_ITEM',x)))
                    IF SC6->C6_PRODUTO == GDFieldGet('C6_PRODUTO',x)
                        nQtd := SC6->(C6_QTDVEN - C6_QTDENT)
                    EndIF    
                EndIF
                RestArea(aAreaSC6)
            EndIF    

            IF GDFieldGet('C6_QTDLIB',x) = 0
                GDFieldPut('C6_QTDLIB',nQtd,x)
            EndIF

        Next

    EndIF

Return lret
