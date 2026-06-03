#include 'totvs.ch'

/*/{Protheus.doc} User Function FA750BRW
    Ponto de entrada para adicao de item de menu na tela de funcoes contas a receber.
    @type  User Function
    @author Klaus Wolfgram
    @since 05/01/2021
    @version 1.0
    /*/
    
User Function F750BROW
    
    aadd(aRotina,{'Alterar Filial'		    ,'U_UFILSE2()'                                                        ,0,6})
    aadd(aRotina,{'Alterar Centro de Custos','custom.pedreira.lajinha.financeiro.pagar.U_ALTERAR_CENTRO_CUSTO_SE2',0,6})

Return

User Function UFILSE2

	IF SE2->E2_SALDO <> SE2->E2_VALOR
		Return fwAlertWarning('Esse titulo possui baixa. A filial nao pode ser alterada!','')
	EndIF

    IF fwAlertYesNo('Confirma a alteracao da filial?','')
	    SE2->(reclock('SE2',.F.),E2_FILIAL := IIF(AllTrim(E2_FILIAL) == '0101','0201','0101'),E2_FILORIG := IIF(AllTrim(E2_FILORIG) == '0101','0201','0101'),msunlock())	
    Else
        Return
    EndIF        

	fwAlertSuccess('Filial atualizada')

Return
