#include 'protheus.ch'
#include 'parmtype.ch'

/*/{Protheus.doc} FA740BRW
//TODO Ponto de entrada da rotina de funcoes contas a receber
@author klaus
@since 10/11/2020
@version 1.0
@return aRotAdic, Array com itens adicionais para o menu de acoes relacionadas de funcoes contas a receber
@description Ponto de entrada para adicao de itens adicionais ao menu de acoes relacioandas de funcoes contas a receber

@type user function

/*/
user function FA740BRW

	Local aRotAdic[0]
	
//	aadd(aRotAdic,{'Boleto Caixa'		,'U_BOLCEF(SE1->E1_FILIAL,SE1->E1_PREFIXO,SE1->E1_NUM)',0,6})
//	aadd(aRotAdic,{'Boleto Bradesco'	,'U_BOLBRAD(SE1->E1_FILIAL,SE1->E1_PREFIXO,SE1->E1_NUM)',0,6})
	aadd(aRotAdic,{'Alterar Filial'		,'U_UFILSE1()',0,6})
	aadd(aRotAdic,{'Compensações'		,'U_IMPFIN01()',0,6})

return aRotAdic

User Function UFILSE1

	IF SE1->E1_SALDO <> SE1->E1_VALOR
		Return MsgStop('Esse titulo possui baixa. A filial nao pode ser alterada')
	EndIF

	IF MsgYesNo("Confirma a alteracao da filial")
		SE1->(reclock('SE1',.F.),E1_FILIAL := IIF(AllTrim(E1_FILIAL) == '0101','0201','0101'),E1_FILORIG := IIF(AllTrim(E1_FILORIG) == '0101','0201','0101'),msunlock())
	Else
		Return			
	EndIF		

	MsgInfo('Filial atualizada')	

Return
