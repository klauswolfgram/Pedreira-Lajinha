#include 'totvs.ch'

/*/{Protheus.doc} User Function APPG010
    Grava o nome do cliente ou do fornecedor nos pedidos de venda
    @type  User Function
    @author Klaus Wolfgram
    @since 18/12/2020
    @version 1.0
    /*/
User Function APPG010

    Local cAliasSQL := getNextAlias()
    Local aArea     := SC5->(getArea())

    BeginSQL Alias cAliasSQL
        SELET * FROM %Table:SC5% SC5
        WHERE SC5.%notdel%
        AND C5_YNOME = ''
        ORDER BY C5_FILIAL,C5_NUM
    EndSQL

    While .Not. (cAliasSQL)->(eof())

        SC5->(dbSetOrder(1),dbGoTo((cAliasSQL)->R_E_C_N_O_))

        IF .Not.(AllTrim(SC5->C5_TIPO) $ 'B/D')
            SC5->(reclock('SC5',.F.),C5_YNOME := posicione('SA1',1,xFilial('SA1')+SC5->(C5_CLIENTE+C5_LOJACLI),'A1_NOME'),msunlock())
        Else
            SC5->(reclock('SC5',.F.),C5_YNOME := posicione('SA2',1,xFilial('SA2')+SC5->(C5_CLIENTE+C5_LOJACLI),'A2_NOME'),msunlock())
        EndIF        

        (cAliasSQL)->(dbSkip())
        
    Enddo

    (cAliasSQL)->(dbCloseArea())

    restarea(aArea)
    
    APPG010()

Return

//-- Atualizacao de nomes de produtos
Static Function APPG010

    Local cAliasSQL := getNextAlias()
    Local aAreaSB2 := SB2->(getArea())

    return

    BeginSQL Alias cAliasSQL
        SELECT * FROM %Table:SB2% SB2
        WHERE SB2.%notdel%
        AND B2_YNOME = ''
        ORDER BY B2_FILIAL, B2_COD
    EndSQL

    While .Not. (cAliasSQL)->(eof())

        SB2->(dbSetOrder(1),dbGoTo((cAliasSQL)->R_E_C_N_O_))
        SB2->(reclock('SB2',.F.),B2_YNOME := posicione('SB1',1,xFilial('SB1',B2_FILIAL)+B2_COD,'B1_DESC'),msunlock())

        (cAliasSQL)->(dbSkip())

    Enddo

    (cAliasSQL)->(dbCloseArea())

    RestArea(aAreaSB2)

Return
