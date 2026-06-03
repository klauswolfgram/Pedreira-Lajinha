#include 'totvs.ch'
#include 'fileio.ch'
//#include "SPEDNFE.ch"
#INCLUDE "FWMVCDEF.CH"

/*/
{Protheus.doc} APPFT001
Programa para operacao de rotinas de pesagem.
Esse programa possui duas funcionalidades basicas, sendo uma para pesagem e atualizacao cadastral de veiculos e motoristas,
e outra para pesagem e geracao de pedido de vendas para faturamento.
@type  User Function
@author Klaus Wolfgram
@since 26/09/2020
@version 1.0
/*/

User Function APPFT001

	Local oDlg      := Nil
	Local oSay      := Nil
	Local oLay      := Nil
	Local oP1       := Nil
	Local oP2       := Nil
	Local oP3       := Nil
	Local oW1       := Nil
	Local oW2       := Nil
	Local oW3       := Nil
	Local oF1       := TFont():New('Arial',,050,,.T.)
	Local oF2       := TFont():New('Arial',,020,,.T.)

	Local aCords    := FWGetDialogSize(oMainWnd)

	Private nRecAtu := 0
	Private oS1     := Nil
	Private cCodTab := Space(TamSX3('DA0_CODTAB')[1])
	Private cDescTab:= Space(TamSX3('DA0_DESCRI')[1])
	Private cCondPag:= Space(TamSX3('E4_CODIGO' )[1])
	Private cDescPag:= Space(TamSX3('E4_DESCRI' )[1])
	Private cTipoPer:= Space(20)
	Private oGet1   := Nil
	Private oMarkBrw:= Nil
	Private cCSS1   := ""
	Private cCSS2   := ""
	Private cPedido := '000001'
	Private cVeiculo:= Space(TamSX3('DA3_COD'   )[1])
	Private cDescVei:= Space(TamSX3('DA3_DESC'  )[1])
	Private cCodPrd := Space(TamSX3('B1_COD'    )[1])
	Private cDescPrd:= Space(TamSX3('B1_DESC'   )[1])
	Private cCliente:= Space(TamSX3('A1_COD'    )[1])
	Private cLojaCli:= Space(TamSX3('A1_LOJA'   )[1])
	Private cNomeCli:= Space(TamSX3('A1_NOME'   )[1])
	Private nPrcPes := 999.99//Transform(0,"@E 999,999.9999")
	Private nVlrPes := 999999.99//Transform(0,"@E 999,999.99")
	Private bPesar  := {|| getPeso(),oTimer:activate()}
	Private bDigitar:= {|| oTimer:deactivate(),digPeso()}
	Private bUpdVeic:= {|| updVeic()}
	Private bIncPed := {|| oTimer:deactivate(),incPed()     ,filtrar(.T.,.T.,2)}
	Private bSegPes := {|| oTimer:deactivate(),incPed(.T.)  ,filtrar(.T.,.T.,2)}
	Private bProcNF := {|| procNF()}
	Private bLimpar := {|| oTimer:deactivate(),limpar()     ,filtrar(.T.,.T.,2), oTimer:activate()}
	Private bAlterar:= {|| alterar()  }
	Private bITicket:= {|| Imprimir(1)}
	Private bImpPed := {|| Imprimir(2)}
	Private bResumo := {|| Imprimir(3)}
	Private aFilBrw := {}
	Private bImpPed2:= {|| speddanfe()}
	Private bReceber:= {|| nRecAtu := SC6->(recno()), getpagto()    ,filtrar(.T.,.T.,nRecAtu)}
	Private nPeso   := 1//getPeso()
	Private cPeso   := transform(nPeso,"@E 999,999.9999")
	Private bFiltro := retfil(1)
	Private cFiltro := Nil
	Private cFilDef := txtfilter(1)
	Private bFilCli := retfil(2)
	Private cFilCli := "SC6->C6_FILIAL == cFilAnt .And. (SC6->(LEFT(C6_UM,2)) == 'TL' .Or. SC6->(LEFT(C6_UM,2)) == 'KG') .And. SC6->C6_CLI == cCliente"
	Private cDefCli := txtfilter(2)
//  Private lDigit  := .F.

	Private oTimer  := Nil

	cCSS1 := "QLineEdit{ border: 1px solid gray;"
	cCSS1 += "border-radius: 3px;"
	cCSS1 += "background-color: #ffffff;"
	cCSS1 += "font: bold 50px Arial;"
	cCSS1 += "color: red;"
	cCSS1 += "padding-left:1px;}"

	cCSS2 := "QLineEdit{ border: 1px solid gray;"
	cCSS2 += "border-radius: 3px;"
	cCSS2 += "background-color: #DCDCDC;"
	cCSS2 += "font: bold 15px Arial;"
	cCSS2 += "color: red;"
	cCSS2 += "padding-left:1px;}"

	cCSS3 := "QLineEdit{ border: 1px solid gray;"
	cCSS3 += "border-radius: 3px;"
	cCSS3 += "background-color: #ffffff;"
	cCSS3 += "font: bold 15px Arial;"
	cCSS3 += "color: black;"
	CCSS3 += "padding-left:1px;}"

	cCSS4 := "QLineEdit{ border: 1px solid gray;"
	cCSS4 += "border-radius: 3px;"
	cCSS4 += "background-color: #DCDCDC;"
	cCSS4 += "font: bold 15px Arial;"
	cCSS4 += "color: black;"
	cCSS4 += "padding-left:1px;}"

	cCSS5 := "QPushButton{ border: 1px solid gray;"
	cCSS5 += "border-radius: 3px;}"
	cCSS5 += "background-color: #DCDCDC;"
	cCSS5 += "font: bold 30px Arial;"
	cCSS5 += "color: black;"
	cCSS5 += "padding-left:1px;}"

	oDlg            := TDIALOG():New(aCords[1],aCords[2],aCords[3],aCords[4],"Pesagem",,,,,CLR_BLACK,CLR_WHITE,,,.T.)

	oLay            := FWLayer():New()
	oLay:init(oDlg,.F.,.T.)
	oLay:addLine('L1',050,.F.)
	oLay:addLine('L2',050,.F.)
	oLay:addCollumn('C1',035,.T.,'L1')
	oLay:addCollumn('C2',065,.T.,'L1')
	oLay:addCollumn('C3',100,.T.,'L2')
	oLay:addWindow('C1','PES','Peso'            ,100,.F.,.T.,{|| },'L1',{|| })
	oLay:addWindow('C2','MEN','Opções'          ,100,.F.,.T.,{|| },'L1',{|| })
	oLay:addWindow('C3','PED','Ultimos Pedidos' ,100,.F.,.T.,{|| },'L2',{|| })

	oP1 := oLay:getWinPanel('C1','PES','L1')
	oP2 := oLay:getWinPanel('C2','MEN','L1')
	oP3 := oLay:getWinPanel('C3','PED','L2')

	oLay:getWindow('C1','PES',@oW1,'L1')
	oLay:getWindow('C2','MEN',@oW2,'L1')
	oLay:getWindow('C3','PED',@oW3,'L2')

	oW1:oTitleBar:oFont := TFont():New('Arial',,16,,.T.)
	oW2:oTitleBar:oFont := TFont():New('Arial',,16,,.T.)
	oW3:oTitleBar:oFont := TFont():New('Arial',,16,,.T.)

	oSay := TSay():New(015,010,{|| 'Peso'},oP1,,oF1,,,,.T.,,,100,,,,,,)

	oTimer := TTimer():New(1000,{||getpeso(.T.)},oDlg)
	oTimer:activate()

	oGet1:= TGet():New(050,010,{|u|if(PCount()>0, nPeso := u,nPeso 	)},oP1,175,050,"@E 999,999.9999",{||.T.},,,,,,.T.,,,{||.F.},,.T.,,,,,'nPeso',,,,.T.)
	oGet1:setCSS(cCSS1)
	oGet1:lHasButton := .F.

	oSay := TSay():New(005,010,{|| 'Veículo: '},oP2,,oF2,,,,.T.,,,050,,,,,,)
	oSay := TSay():New(025,010,{|| 'Cliente: '},oP2,,oF2,,,,.T.,,,050,,,,,,)
	oSay := TSay():New(045,010,{|| 'Tabela:  '},oP2,,oF2,,,,.T.,,,050,,,,,,)
	oSay := TSay():New(065,010,{|| 'Produto: '},oP2,,oF2,,,,.T.,,,050,,,,,,)
	oSay := TSay():New(105,010,{|| 'Valor:   '},oP2,,oF2,,,,.T.,,,050,,,,,,)

	oGet2:= TGet():New(005,050,{|u|if(PCount()>0, cVeiculo := u,cVeiculo 	)},oP2,080,015,,{||.T.},,,,,,.T.,,,{||.T.},,.T.,,,,,'cVeiculo',,,,.T.)
	oGet2:cF3 := 'DA3'
	oGet2:bChange := {|| cDescVei := posicione('DA3',1,xFilial('DA3')+cVeiculo,'DA3_DESC'), oGet3:ctrlRefresh(), IF(DA3->DA3_TARA = 0,MsgAlert('O veículo informado não possui TARA registrada.','Atenção'),Nil)}
	oGet2:setCSS(cCSS3)

	oGet3:= TGet():New(005,140,{|u|if(PCount()>0, cDescVei := u,cDescVei 	)},oP2,140,015,,{||.T.},,,,,,.T.,,,{||.F.},,.T.,,,,,'cDescVei',,,,.T.)
	oGet3:setCSS(cCSS4)

	oGet4:= TGet():New(025,050,{|u|if(PCount()>0, cCliente := u,cCliente 	)},oP2,080,015,,{||.T.},,,,,,.T.,,,{||.T.},,.T.,,,,,'cCliente',,,,.T.)
	oGet4:cF3 := 'SA1'
	oGet4:setCSS(cCSS3)
//  oGet4:bChange := {|| lastped()}

	oGet5:= TGet():New(025,140,{|u|if(PCount()>0, cLojaCli := u,cLojaCli 	)},oP2,025,015,,{||.T.},,,,,,.T.,,,{||.F.},,.T.,,,,,'cLojaCli',,,,.T.)
	oGet5:bChange := {|| SA1->(dbSetOrder(1),dbSeek(xFilial('SA1')+cCliente+cLojaCli)),;
		cNomeCli := SA1->A1_NOME,;
		cCodTab  := SA1->A1_TABELA,;
		cDescTab := IIF(.Not. Empty(cCodTab) .And. DA0->(dbSetOrder(1),dbSeek(xFilial('DA0')+cCodTab)),DA0->DA0_DESCRI,''),;
		filtrar(.T.,.T.,2),;
		oGet6:ctrlRefresh(),;
		oGet7:ctrlRefresh(),;
		oGet8:ctrlRefresh()}

	oGet5:setCSS(cCSS4)

	oGet6:= TGet():New(025,170,{|u|if(PCount()>0, cNomeCli := u,cNomeCli 	)},oP2,110,015,,{||.T.},,,,,,.T.,,,{||.F.},,.T.,,,,,'cNomeCli',,,,.T.)
	oGet6:setCSS(cCSS4)

	oGet7:= TGet():New(045,050,{|u|if(PCount()>0, cCodTab := u,cCodTab 	    )},oP2,080,015,,{||.T.},,,,,,.T.,,,{||.F.},,.T.,,,,,'cCodTab',,,,.T.)
	oGet7:cF3 := 'DA0'
	oGet7:setCSS(cCSS4)

	oGet8:= TGet():New(045,140,{|u|if(PCount()>0, cDescTab := u,cDescTab 	)},oP2,140,015,,{||.T.},,,,,,.T.,,,{||.F.},,.T.,,,,,'cDescTab',,,,.T.)
	oGet8:setCSS(cCSS4)

	oGet9:= TGet():New(065,050,{|u|if(PCount()>0, cCodPrd := u ,cCodPrd 	)},oP2,080,015,,{||.T.},,,,,,.T.,,,{||.T.},,.T.,,,,,'cCodPrd',,,,.T.)
	oGet9:cF3 := 'ZSB1BR'
	oGet9:bChange := {|| cDescPrd := posicione('SB1',1,xFilial('SB1')+cCodPrd,'B1_DESC'),getPreco(),getValor(),oGetA:ctrlRefresh(),oGetB:ctrlRefresh(),oGetC:ctrlRefresh()}
	oGet9:setCSS(cCSS3)

	oGetA:= TGet():New(065,140,{|u|if(PCount()>0, cDescPrd := u,cDescPrd 	)},oP2,140,015,,{||.T.},,,,,,.T.,,,{||.F.},,.T.,,,,,'cDescPrd',,,,.T.)
	oGetA:setCSS(cCSS4)

	oGetB:= TGet():New(105,050,{|u|if(PCount()>0, nPrcPes := u,nPrcPes 	    )},oP2,100,015,"@E 999,999,999.9999",{||.T.},,,,,,.T.,,,{||.F.},,.T.,,,,,'nPrcPes',,,,.T.)
	oGetB:setCSS(cCSS2)
//  oGetB:bChange := {|| lDigit := .T., getValor(), oGetC:ctrlRefresh()}

	oGetC:= TGet():New(105,160,{|u|if(PCount()>0, nVlrPes := u,nVlrPes 	    )},oP2,100,015,"@E 999,999,999.99",{||.T.},,,,,,.T.,,,{||.F.},,.T.,,,,,'nVlrPes',,,,.T.)
	oGetC:setCSS(cCSS2)

	oBtn := TButton():New(005,300,"Capturar Peso"       ,oP2,bPesar    ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(025,300,"Digitar Peso"        ,oP2,bDigitar  ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(045,300,"Atualizar Tara"      ,oP2,bUpdVeic  ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(065,300,"Gerar Pedido"        ,oP2,bIncPed   ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(065,360,"Add. Pesagem"        ,oP2,bSegPes   ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(085,300,"Preparar Nota"       ,oP2,bProcNF   ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(105,300,"Limpar"              ,oP2,bLimpar   ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(125,300,"Fechamento"          ,oP2,bResumo   ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(005,360,"Imp. Ticket"         ,oP2,bITicket  ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(025,360,"Imp. Pedido"         ,oP2,bImpPed   ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(045,360,"Danfe"               ,oP2,bImpPed2  ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(085,360,"Receber"             ,oP2,bReceber  ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)

	oBtn := TButton():New(105,360,"Alterar"             ,oP2,bAlterar   ,050,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtn:setCSS(cCSS5)


	bFiltro := retfil(1)
	cFiltro := "SC6->C6_FILIAL == cFilAnt .And. (SC6->(LEFT(C6_UM,2)) == 'TL' .Or. SC6->(LEFT(C6_UM,2)) == 'KG')"

	//-- Atualiza formas de pagamento
	u_updfmpg()

	filtrar(.F.)

	//-- Componente com a lista de itens dos ultimos pedidos gerados
	oMarkBrw					:= FwBrowse():New()
	oMarkBrw:DisableReport()
	oMarkBrw:SetOwner(oP3)
	oMarkBrw:SetDataQuery(.F.)
	oMarkBrw:SetDataTable(.T.)
	oMarkBrw:SetDescription("Ultimos pedidos")
	oMarkBrw:SetAlias('SC6')
	oMarkBrw:SetColumns(fColunas())
	oMarkBrw:Activate()

	oDlg:lCentered  := .T.
	oDlg:Activate()

Return

//-- Alterar Pedido
Static Function alterar

	Private cCadastro   := 'Pesagem - Pedreira Lajinha'
	Private INCLUI      := .F.
	Private ALTERA      := .T.
	//Private aRotina     := StaticCall(MATA410,MenuDef)
	Private aRotina     := fMenuDef()
	Private nOpc        := 4
	Private aCols[0]
	Private aHeader[0]
	Private aColsGrade[0]
	Private aHeadGrade[0]
	Private ACOLTRFEXC[0]

	aHeader := fHeader()
	aCols := fCols(3)

	Pergunte("MTA410",.F.)

	SC5->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_NUM)))
	A410Altera('SC5',SC5->(recno()),4)

Return

//-- Botao para limpar os dados da tela
Static Function limpar

	cCodTab := Space(TamSX3('DA0_CODTAB')[1])
	cDescTab:= Space(TamSX3('DA0_DESCRI')[1])
	cCondPag:= Space(TamSX3('E4_CODIGO' )[1])
	cDescPag:= Space(TamSX3('E4_DESCRI' )[1])
	cTipoPer:= Space(20)
	cVeiculo:= Space(TamSX3('DA3_COD'   )[1])
	cDescVei:= Space(TamSX3('DA3_DESC'  )[1])
	cCodPrd := Space(TamSX3('B1_COD'    )[1])
	cDescPrd:= Space(TamSX3('B1_DESC'   )[1])
	cCliente:= Space(TamSX3('A1_COD'    )[1])
	cLojaCli:= Space(TamSX3('A1_LOJA'   )[1])
	cNomeCli:= Space(TamSX3('A1_NOME'   )[1])
	nPrcPes := 999.99//Transform(0,"@E 999,999.9999")
	nVlrPes := 999999.99//Transform(0,"@E 999,999.99")

	oGet2:ctrlRefresh()
	oGet3:ctrlRefresh()
	oGet4:ctrlRefresh()
	oGet5:ctrlRefresh()
	oGet6:ctrlRefresh()
	oGet7:ctrlRefresh()
	oGet8:ctrlRefresh()
	oGet9:ctrlRefresh()
	oGetA:ctrlRefresh()
	oGetB:ctrlRefresh()
	oGetC:ctrlRefresh()

Return

//-- Funcao para recebimento de valores do cliente
Static Function getpagto

	Local nOpcao := 0

	IF Empty(SC6->C6_NOTA)
		MsgAlert('Prepare o documento de saida','Atencao')
		Return
	EndIF

	SC5->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_NUM)))

	nOpcao := Aviso('Forma de pagamento','Selecione a forma de pagamento.',{'Dinheiro','Boleto','Outros'},2)

	IF nOpcao = 1

		//-- Pagamento em dinheiro
		lret := getdinheiro()

		//-- Grava forma de pagamento em dinheiro
		IF lret
			IF SC5->(fieldpos('C5_YFORMPG')) > 0
				SC5->(reclock('SC5',.F.),C5_YFORMPG := 'DINHEIRO',msunlock())
			EndIF
		EndIF

	ElseIF nOpcao = 2

		//-- Forma de pagamento por boleto
		U_BOLBRAD(SC6->C6_FILIAL,SC6->C6_SERIE,SC6->C6_NOTA)

		//-- Grava forma de pagamento por boleto
		IF SE1->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_SERIE+C6_NOTA)))
			IF .Not. Empty(SE1->E1_NUMBCO)
				IF SC5->(fieldpos('C5_YFORMPG')) > 0
					SC5->(reclock('SC5',.F.),C5_YFORMPG := 'BOLETO',msunlock())
				EndIF
			EndIF
		EndIF

	Else

		//-- Forma de pagamento diversos
		Fina087a()

		//-- Grava forma de pagamento pela opcao diversos
		IF SE1->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_SERIE+C6_NOTA)))
			IF SE1->E1_SALDO <> SE1->E1_VALOR
				IF SC5->(fieldpos('C5_YFORMPG')) > 0
					SC5->(reclock('SC5',.F.),C5_YFORMPG := 'DIVERSOS',msunlock())
				EndIF
			EndIF
		EndIF

	EndIF

	//-- Atualiza a tela
	oMarkBrw:refresh()

Return

//-- Funcao para recebimento em dinheiro
Static Function getdinheiro

	Local cAliasSQL := ''
	Local cSQL      := ''
	Local cBcoGav   := ''
	Local cAgeGav   := ''
	Local cCtaGav   := ''
	Local nSaldo    := 0
	Local nValor    := 0
	Local nTroco    := 0
	Local nVlrAux   := 0
	Local nOpcao    := 0
	Local oDlgTrc   := Nil
	Local oSayTrc   := Nil
	Local oGetSld   := Nil
	Local oGetVlr   := Nil
	Local oGetTrc   := Nil
	Local oGetGav   := Nil
	Local oBtnCon   := Nil
	Local oBtnCan   := Nil
	Local oFonte    := TFont():New('Arial',,015,,.T.)
	Local aBaixa    := {}

	Private lMsErroAuto := .F.

	cAliasSQL       := getNextAlias()

	BeginSQL Alias cAliasSQL
        SELECT IsNull(SUM(E1_SALDO),0) E1_SALDO 
        FROM %Table:SE1% SE1
        WHERE SE1.%notdel%
        AND E1_FILIAL = %Exp:xFilial("SE1")%
        AND E1_PREFIXO = %Exp:SC6->C6_SERIE%
        AND E1_NUM  = %Exp:SC6->C6_NOTA%
        AND E1_CLIENTE = %Exp:SC6->C6_CLI%
        AND E1_LOJA = %Exp:SC6->C6_LOJA%
        AND E1_TIPO = 'NF'
	EndSQL

	cSQL := getLastQuery()[2]

	(cAliasSQL)->(dbEval({|| nSaldo := E1_SALDO}),dbCloseArea())

	oDlgTrc := TDIALOG():New(0,0,300,600,"Recebimento",,,,,CLR_BLACK,CLR_WHITE,,,.T.)

	oSayTrc := TSay():New(010,010,{|| 'Saldo'},oDlgTrc,,oFonte,,,,.T.,,,100,,,,,,)
	oGetSld := TGet():New(010,060,{|u|if(PCount()>0, nSaldo := u,nSaldo)},oDlgTrc,100,015,"@E 999,999,999.99",{||.T.},,,,,,.T.,,,{||.F.},,.T.,,,,,'nSaldo',,,,.T.)

	oSayTrc := TSay():New(030,010,{|| 'Valor'},oDlgTrc,,oFonte,,,,.T.,,,100,,,,,,)
	oGetVlr := TGet():New(030,060,{|u|if(PCount()>0, nValor := u,nValor)},oDlgTrc,100,015,"@E 999,999,999.99",{||.T.},,,,,,.T.,,,{||.T.},,.T.,,,,,'nValor',,,,.T.)
	oGetVlr:bChange := {|| nTroco := IIF(nValor > nSaldo, nValor - nSaldo, 0), oGetTrc:ctrlRefresh()}

	oSayTrc := TSay():New(050,010,{|| 'Troco'},oDlgTrc,,oFonte,,,,.T.,,,100,,,,,,)
	oGetTrc := TGet():New(050,060,{|u|if(PCount()>0, nTroco := u,nTroco)},oDlgTrc,100,015,"@E 999,999,999.99",{||.T.},,,,,,.T.,,,{||.F.},,.T.,,,,,'nTroco',,,,.T.)

	SA6->(dbSetOrder(1),dbSeek(xFilial('SA6')+'GAV'))

	cBcoGav := SA6->A6_COD
	cAgeGav := SA6->A6_AGENCIA
	cCtaGav := SA6->A6_NUMCON

	oSayTrc := TSay():New(070,010,{|| 'Gaveta'   },oDlgTrc,,oFonte,,,,.T.,,,100,,,,,,)

	oGetGav := TGet():New(070,060,{|u|if(PCount()>0, cBcoGav := u,cBcoGav)},oDlgTrc,050,015,"@!",{||.T.},,,,,,.T.,,,{||.T.},,.T.,,,,,'cBcoGav',,,,.T.); oGetGav:cF3 := 'SA6'
	oGetGav := TGet():New(070,120,{|u|if(PCount()>0, cAgeGav := u,cAgeGav)},oDlgTrc,050,015,"@!",{||.T.},,,,,,.T.,,,{||.T.},,.T.,,,,,'cAgeGav',,,,.T.)
	oGetGav := TGet():New(070,180,{|u|if(PCount()>0, cCtaGav := u,cCtaGav)},oDlgTrc,050,015,"@!",{||.T.},,,,,,.T.,,,{||.T.},,.T.,,,,,'cCtaGav',,,,.T.)

	oBtnCon := TButton():New(010,170,"Confirmar" ,oDlgTrc,{|| nOpcao := 1, oDlgTrc:end()},060,015,,,.F.,.T.,.F.,,.F.,,,.F.)
	oBtnCan := TButton():New(030,170,"Cancelar"  ,oDlgTrc,{|| nOpcao := 0, oDlgTrc:end()},060,015,,,.F.,.T.,.F.,,.F.,,,.F.)

	oDlgTrc:lCentered := .T.
	oDlgTrc:activate()

	IF nOpcao <> 1
		Return .F.
	EndIF

	IF nValor <= 0
		MsgStop('Valor Invalido')
		Return
	EndIF

	IF .Not. SA6->(dbSetOrder(1),dbseek(xFilial('SA6')+cBcoGav+cAgeGav+cCtaGav))
		MsgStop('Banco/Agencia/Conta invalidos')
		Return
	EndIF

	nVlrAux := nValor - nTroco

	cAliasSQL := getNextAlias()

	BeginSQL Alias cAliasSQL
        SELECT *
        FROM %Table:SE1% SE1
        WHERE SE1.%notdel%
        AND E1_FILIAL   = %Exp:xFilial("SE1")%
        AND E1_PREFIXO  = %Exp:SC6->C6_SERIE%
        AND E1_NUM      = %Exp:SC6->C6_NOTA%
        AND E1_CLIENTE  = %Exp:SC6->C6_CLI%
        AND E1_LOJA     = %Exp:SC6->C6_LOJA%
        AND E1_TIPO     = 'NF'
        ORDER BY E1_PARCELA
	EndSQL

	While .Not. (cAliasSQL)->(eof())

		SE1->(dbSetOrder(1),dbGoTo((cAliasSQL)->R_E_C_N_O_))

		cHistBaixa := "BAL. - VlrR$: " + cValToChar(nValor) + ' TrocoR$: ' + cValToChar(nTroco)
		nVlrBaixa  := IIF(SE1->E1_SALDO > nVlrAux,SE1->E1_SALDO,nVlrAux)
		nVlrAux    -= SE1->E1_SALDO

		aBaixa      := {}
		aadd(aBaixa,{"E1_PREFIXO"   ,SE1->E1_PREFIXO,Nil})
		aadd(aBaixa,{"E1_NUM"       ,SE1->E1_NUM    ,Nil})
		aadd(aBaixa,{"E1_TIPO"      ,SE1->E1_TIPO   ,Nil})
		aadd(aBaixa,{"E1_PARCELA"   ,SE1->E1_PARCELA,Nil})
		aadd(aBaixa,{"E1_CLIENTE"   ,SE1->E1_CLIENTE,Nil})
		aadd(aBaixa,{"E1_LOJA"      ,SE1->E1_LOJA   ,Nil})
		aadd(aBaixa,{"E1_NATUREZ"   ,SE1->E1_NATUREZ,Nil})
		aadd(aBaixa,{"AUTMOTBX"     ,"NOR"          ,Nil})
		aadd(aBaixa,{"AUTBANCO"     ,cBcoGav        ,Nil})
		aadd(aBaixa,{"AUTAGENCIA"   ,cAgeGav        ,Nil})
		aadd(aBaixa,{"AUTCONTA"     ,cCtaGav        ,Nil})
		aadd(aBaixa,{"AUTDTBAIXA"   ,ddatabase      ,Nil})
		aadd(aBaixa,{"AUTDTCREDITO" ,ddatabase      ,Nil})
		aadd(aBaixa,{"AUTHIST"      ,cHistBaixa     ,Nil})
		aadd(aBaixa,{"NVALREC"      ,nVlrBaixa      ,Nil})

		lMsErroAuto := .F.

		MSExecAuto({|x,y| Fina070(x,y)},aBaixa,3)

		IF lMsErroAuto
			MostraErro()
			Return
		EndIF

		IF nVlrAux <= 0
			Exit
		EndIF

		(cAliasSQL)->(dbSkip())

	Enddo

	MsgInfo('Recebimento confirmado')

Return .T.

//-- Funcao para retornar o ultimo pedido em aberto do cliente
Static Function lastped

	Local cAliasSQL := getNextAlias()
	Local nRecSC6   := 0

	BeginSQL Alias cAliasSQL
        SELECT TOP 1 * FROM %Table:SC6% SC6
        WHERE SC6.%notdel%
        AND C6_FILIAL   = %Exp:SC6->C6_FILIAL%
        AND C6_CLI      = %Exp:cCliente%
        AND C6_UM       = 'TL'
        ORDER BY C6_NUM DESC, C6_ITEM DESC
	EndSQL

	(cAliasSQL)->(dbEval({||nRecSC6 := R_E_C_N_O_}),dbCloseArea())

	//filtrar()

	IF nRecSC6 > 0
		SC6->(dbGoTo(nRecSC6))
		oMarkBrw:goTo(nRecSC6,.T.)
	EndIF

	filtrar()

Return

Static Function txtfilter(nOpc)

	Default nOpc := 1

	IF nOpc = 1
		Return "SC6->C6_FILIAL == cFilAnt .And. (SC6->(LEFT(C6_UM,2)) == 'TL' .Or. SC6->(LEFT(C6_UM,2)) == 'KG')"
	ElseIF nOpc = 2
		Return "SC6->C6_FILIAL == cFilAnt .And. (SC6->(LEFT(C6_UM,2)) == 'TL' .Or. SC6->(LEFT(C6_UM,2)) == 'KG') .And. SC6->C6_CLI == cCliente "
	EndIF

Return ''

Static Function retfil(nOpc)

	Default nOpc := 1

	IF nOpc = 2
		Return {|| SC6->C6_FILIAL == cFilAnt .And. (SC6->(LEFT(C6_UM,2)) == 'TL' .Or. SC6->(LEFT(C6_UM,2)) == 'KG') .And. SC6->C6_CLI == cCliente}
	EndIF

Return {|| SC6->C6_FILIAL == cFilAnt .And. (SC6->(LEFT(C6_UM,2)) == 'TL' .Or. SC6->(LEFT(C6_UM,2)) == 'KG')}

//-- Funcao auxiliar para impressao do pedido 
Static Function imprimir(nOpc)

	Default nOpc := 1

	IF nOpc = 1
		U_IMPFT001()
	ElseIF nOpc = 2
		U_IMPFT002()
	ElseIF nOpc = 3
		U_IMPFT003()
	EndIF

Return

//-- Funcao auxiliar para retorno do preco do produto
Static Function getPreco

	Local nPreco := SB1->B1_PRV1
	Local aAreaDA0 := DA0->(getArea())
	Local aAreaDA1 := DA1->(getArea())

	IF .Not. Empty(cCodTab)

		IF DA0->(dbSetOrder(1),dbSeek(xFilial("DA0")+cCodTab))

			IF DA1->(dbSetOrder(1),dbSeek(DA0->(DA0_FILIAL+DA0_CODTAB)+SB1->B1_COD))

				nPreco := DA1->DA1_PRCVEN

				While .Not. DA1->(eof()) .And. DA1->(DA1_FILIAL+DA1_CODTAB+DA1_CODPRO) == DA0->(DA0_FILIAL+DA0_CODTAB) + SB1->B1_COD

					IF SA1->A1_TIPO == 'F' .And. DA1->DA1_TIPPRE == '2'

						nPreco := DA1->DA1_PRCVEN

					ElseIF SA1->A1_TIPO <> 'F' .And. DA1->DA1_TIPPRE == '1'

						nPreco := DA1->DA1_PRCVEN

					EndIF

					DA1->(dbSkip())

				Enddo

			EndIF

		EndIF

	EndIF

	nPrcPes := nPreco

	RestArea(aAreaDA0)
	RestArea(aAreaDA1)

Return

Static Function fTrigger

	Local cCampo := strtran(readvar(),'M->','')
	Local xVlr   := &(readvar())

	IF cCampo == 'C6_PRCVEN'

		nVlr    := gdfieldget('C6_PRCVEN'   )
		nAux    := gdfieldget('C6_PRUNIT'   )
		nPDesc  := gdfieldget('C6_DESCONT'  )
		nVDesc  := gdfieldget('C6_VALDESC'  )

		IF nPDesc = 0 .And. nVDesc = 0
			gdfieldput('C6_PRUNIT',nVlr)
			A410MultT()
			Return nVlr
		Else
			Return nAux
		EndIF

	EndIF

Return xVlr

//-- Funcao para retorno do valor total
Static Function getValor

	Local nValor := 1

	IF .Not. DA3->(dbSetOrder(1),dbSeek(xFilial('DA3')+cVeiculo)) .Or. Empty(cVeiculo)

        /*/
		IF .Not. Empty(cVeiculo)
			MsgStop('Veiculo nao informado ou nao encontrado','Erro')
		EndIF
        /*/

	EndIF

	IF AllTrim(SB1->B1_UM) == 'TL'
		nValor := ((nPeso - DA3->DA3_TARA) / 1000) * nPrcPes
	Else
		nValor := (nPeso - DA3->DA3_TARA) * nPrcPes
	EndIF

	nVlrPes    := Round(nValor,2)

Return

//-- Recupera as colunas da tabela de itens de pedido
Static Function fColunas

	Local aColunas[0]
	Local oColuna

	IF SX3->(dbSetOrder(2),dbSeek('C5_YFORMPG'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{|| posicione('SC5',1,xFilial('SC5',SC6->C6_FILIAL) + SC6->C6_NUM,'C5_YFORMPG')}"))
		oColuna:setTitle('Form. Pagto.')
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C5_EMISSAO'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{|| posicione('SC5',1,xFilial('SC5',SC6->C6_FILIAL) + SC6->C6_NUM,'C5_EMISSAO')}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_NUM'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||" + SX3->X3_CAMPO + "}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_ITEM'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||" + SX3->X3_CAMPO + "}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_NOTA'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||" + SX3->X3_CAMPO + "}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_SERIE'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||" + SX3->X3_CAMPO + "}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_DESCRI'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||SUBSTR(SC6->C6_DESCRI,1,15)}"))
		oColuna:setTitle(SX3->(X3Titulo()))
//      oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setSize(15)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('A1_NOME'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||POSICIONE('SA1',1,XFILIAL('SA1',SC6->C6_FILIAL)+SC6->(C6_CLI+C6_LOJA),'A1_NOME')}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_PRODUTO'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||" + SX3->X3_CAMPO + "}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_UM'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||" + SX3->X3_CAMPO + "}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_CLI'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||" + SX3->X3_CAMPO + "}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_LOJA'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||" + SX3->X3_CAMPO + "}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_QTDVEN'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||" + SX3->X3_CAMPO + "}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_PRCVEN'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||" + SX3->X3_CAMPO + "}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

	IF SX3->(dbSetOrder(2),dbSeek('C6_VALOR'))

		oColuna := FWBrwColumn():New()
		oColuna:setData(&("{||" + SX3->X3_CAMPO + "}"))
		oColuna:setTitle(SX3->(X3Titulo()))
		oColuna:setSize(SX3->X3_TAMANHO)
		oColuna:setDecimal(SX3->X3_DECIMAL)
		oColuna:setPicture(SX3->X3_PICTURE)

		aadd(aColunas,oColuna)

	EndIF

Return aColunas

//-- Programa para processar NF
Static Function procNF

	Local lOk       := .F.
	Local cRetNF    := ''
	Local nControle := 0

	IF SC6->C6_QTDENT >= SC6->C6_QTDVEN
		MsgInfo('Não há saldo a faturar nesse pedido','Pedido Faturado')
	Else
		SC5->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_NUM)),Ma410PvNfs(Alias(),Recno(),2))
	EndIF

	IF .Not. SF2->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_NOTA+C6_SERIE)))
		MsgStop('Nota Fiscal não encontrada','Erro')
		oMarkBrw:UpdateBrowse(.T.)
		Return
	EndIF

	IF .Not. Empty(SF2->F2_CHVNFE)
		MsgInfo('Nota Fiscal já transmitida.' + CRLF + 'Chave NFE: ' + SF2->F2_CHVNFE)
		oMarkBrw:UpdateBrowse(.T.)
		Return
	EndIF

	IF AllTrim(SC6->C6_SERIE) == 'UNI'
		oMarkBrw:UpdateBrowse(.T.)
		Return
	EndIF

	IF .Not. MsgYesNo('Deseja transmitir a nota ' + AllTrim(SC6->C6_NOTA) + ' / ' + AllTrim(SC6->C6_SERIE) + '?','Transmissão NFe')
		oMarkBrw:UpdateBrowse(.T.)
		Return
	EndIF

	bFiltraBrw := {|| .T.}

	SpedNFeRe2(SC6->C6_SERIE,SC6->C6_NOTA,SC6->C6_NOTA,.F.,.F.)

	do While .Not. lOk

		dbSelectArea('SF2')
		dbSetOrder(1)

		IF dbSeek(SC6->(C6_FILIAL+C6_NOTA+C6_SERIE))

			IF AllTrim(SF2->F2_FIMP) $ "T|S"

				cRetNF := checkNfe(SC6->C6_SERIE,SC6->C6_NOTA)

				IF cRetNF <> '001'

					lOk := .F.

				Else

					lOk := .T.

				EndIF

			Else

				lOk := .F.

			EndIF

		Else

			MsgStop('Nota Fiscal não encontrada','Erro')
			oMarkBrw:UpdateBrowse(.T.)
			Return

		EndIF

		nControle++
		Sleep(1000)

		IF nControle >= 5

			IF MsgYesNo('Não foi possível transmitir a nota, deseja continuar tentando?','Transmissão NFe')

				nControle := 0

			Else

				MsgStop('Operação cancelada')
				Exit

			EndIF

		EndIF

	Enddo

	filtrar()

Return

//-- Programa para inclusao do pedido de vendas
Static Function incPed(lSegPes)

	Local nRetorno      := 0   //SC5->(A410Inclui(Alias(),recno(),4,.F.))
	Local lRetorno      := .F. //nRetorno == 1
	Local cCampo        := ''
	Local cNewPed       := ''
	Local x

	Default lSegPes     := .F.

	Private cCadastro   := 'Pesagem - Pedreira Lajinha'
	Private INCLUI      := .T.
	Private ALTERA      := .F.
	//Private aRotina     := StaticCall(MATA410,MenuDef)
	Private aRotina     := fMenuDef()
	Private nOpc        := 3
	Private aCols[0]
	Private aHeader[0]
	Private aColsGrade[0]
	Private aHeadGrade[0]

	Pergunte("MTA410",.F.)

	IF .Not. Empty(SC6->C6_NOTA)
		lSegPes := .F.
	EndIF

	lSA1 := SA1->(dbSetOrder(1),dbSeek(xFilial('SA1')+cCliente+cLojaCli))
	lSE4 := SE4->(dbSetOrder(1),dbSeek(xFilial('SE4')+SA1->A1_COND))
	lSED := SED->(dbSetOrder(1),dbSeek(xFilial('SED')+SA1->A1_NATUREZ))
	lSB1 := SB1->(dbSetOrder(1),dbSeek(xFilial('SB1')+cCodPrd))
	lDA0 := DA0->(dbSetOrder(1),dbSeek(xFilial('DA0')+cCodTab))
	lDA3 := DA3->(dbSetOrder(1),dbSeek(xFilial('DA3')+cVeiculo))
	lDA4 := DA4->(dbSetOrder(1),dbSeek(xFilial('DA4')+DA3->DA3_MOTORI))

	IF lSegPes
		SC5->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_NUM)))
	EndIF

	IF .Not. lSA1
		SA1->(dbGoTop())
	EndIF

	IF .Not. lSE4
		SE4->(dbGoTop())
	EndIF

	IF .Not. lSED
		SED->(dbGoTop())
	EndIF

	IF .Not. lSB1
		SB1->(dbGoTop())
	EndIF

	IF Empty(SB1->B1_TS)
		SF4->(dbSetOrder(1),dbSeek(xFilial('SF4')+'517'))
	Else
		SF4->(dbSetOrder(1),dbSeek(xFilial('SF4')+SB1->B1_TS))
	EndIF

	IF lDA0
		lDA1 := DA1->(dbSetOrder(1),dbSeek(xFilial('DA1')+DA0->DA0_CODTAB+SB1->B1_COD))
	Else
		lDA1 := .F.
	EndIF

	IF .Not. lDA3
		DA3->(dbGoTop())
	EndIF

	IF .Not. lDA4
		DA4->(dbGoTop())
	EndIF

	SX3->(dbSetOrder(1),dbSeek('SC5'))

	While .Not. SX3->(eof()) .And. SX3->X3_ARQUIVO = 'SC5'

		cCampo                  := AllTrim(SX3->X3_CAMPO)

		IF AllTrim(cCampo) == 'C5_NUM'
			IF lSegPes
				M->C5_NUM       := SC6->C6_NUM
			Else
				M->&(cCampo)    := Criavar(cCampo,.T.)
			EndIF
		ElseIF AllTrim(cCampo) == 'C5_NUMPR'
			M->C5_NUMPR         := ''
		Else
			M->&(cCampo)        := Criavar(cCampo,.T.)
		EndIF

		SX3->(dbSkip())

	Enddo

	M->C5_TIPO          := 'N'
	M->C5_CLIENTE       := SA1->A1_COD
	M->C5_LOJACLI       := SA1->A1_LOJA
	M->C5_TIPOCLI       := SA1->A1_TIPO
	M->C5_CLIENT        := SA1->A1_COD
	M->C5_LOJACLI       := SA1->A1_LOJA
	M->C5_CONDPAG       := SE4->E4_CODIGO
	M->C5_YMSGNFE       := SA1->A1_YMSGNFE
	M->C5_TPFRETE       := 'S'
	M->C5_PESOL         := 0
	M->C5_PBRUTO        := 0
	M->C5_VOLUME1       := 1
	M->C5_ESPECI1       := 'GRANEL'
	M->C5_NATUREZ       := SED->ED_CODIGO
	M->C5_VEICULO       := DA3->DA3_COD
	M->C5_MOEDTIT       := 1
	M->C5_LIBEROK       := ''
	M->C5_REIMP         := 0
	M->C5_YFORMPG       := IIF(Empty(SA1->A1_TIPPER),'','PERIODO')

	aHeader             := fHeader()
	IF lSegPes
		aCols           := fCols(2)
	Else
		aCols           := fCols(1)
	EndIF

	IF lSegPes

		cFilPed := SC6->C6_FILIAL
		cNumPed := SC6->C6_NUM

		//-- Deleta o cabecalho do pedido
		cSQL := 'UPDATE ' + RetSQLName('SC5')
		cSQL += CRLF + "SET D_E_L_E_T_ = '*', R_E_C_D_E_L_ = R_E_C_N_O_"
		cSQL += CRLF + "WHERE C5_FILIAL = '" + cFilPed + "' "
		cSQL += CRLF + "AND C5_NUM = '" + cNumPed + "' "

		TCSQLExec(cSQL)

		//-- Deleta as liberações do pedido
		cSQL := 'UPDATE ' + RetSQLName('SC9')
		cSQL += CRLF + "SET D_E_L_E_T_ = '*', R_E_C_D_E_L_ = R_E_C_N_O_"
		cSQL += CRLF + "WHERE C9_FILIAL = '" + cFilPed + "' "
		cSQL += CRLF + "AND C9_PEDIDO = '" + cNumPed + "' "

		TCSQLExec(cSQL)

		//-- Deleta os itens do pedido
		cSQL := 'UPDATE ' + RetSQLName('SC6')
		cSQL += CRLF + "SET D_E_L_E_T_ = '*', R_E_C_D_E_L_ = R_E_C_N_O_"
		cSQL += CRLF + "WHERE C6_FILIAL = '" + cFilPed + "' "
		cSQL += CRLF + "AND C6_NUM = '" + cNumPed + "' "

		TCSQLExec(cSQL)

	EndIF

	For x := 1 To Len(aCols)
		MatGrdMont(x)
	Next

	nRetorno            := SC5->(A410Inclui(Alias(),recno(),4,.T.))
	lRetorno            := nRetorno == 1

	//-- Gambiarra para atualizar nomes de clientes e fornecedores nos pedidos de vendas e descricao de produto na tabela de saldos
	U_APPG010()

	IF lRetorno
		cNewPed         := M->C5_NUM
		MsgInfo('Pedido ' + cNewPed + ' incluido com sucesso','APPFT001')
		SC6->(dbSetOrder(1),ordDescend(1,,.T.))
	EndIF

	IF .Not. Empty(cNewPed)
		dbSeek(xFilial('SC6')+cNewPed)
	EndIF

	IF Empty(SA1->A1_TIPPER)
		IF MsgYesNo('Deseja preparar a nota de saída?','NF Saída')
			procNF()
		EndIF
	EndIF

	//-- grava o nome do cliente ou fornecedor nas notas de saida
	updnmf2()

Return lRetorno

Static Function updnmf2

	Local cSQL := ''

	cSQL := "UPDATE " + RetSQLName("SF2")
	cSQL += CRLF + "SET F2_YNOME = A1_NOME "
	cSQL += CRLF + "FROM " + RetSQLName("SF2") + " SF2 "
	cSQL += CRLF + "JOIN " + RetSQLName("SA1") + " SA1 ON SA1.D_E_L_E_T_ = '' AND A1_COD = F2_CLIENTE AND A1_LOJA = F2_LOJA"
	cSQL += CRLF + "WHERE SF2.D_E_L_E_T_ = '' "
	cSQL += CRLF + "AND F2_YNOME = '' "
	cSQL += CRLF + "AND F2_TIPO NOT IN ('B','D') "

	TCSQLExec(cSQL)

	cSQL := "UPDATE " + RetSQLName("SF2")
	cSQL += CRLF + "SET F2_YNOME = A2_NOME "
	cSQL += CRLF + "FROM " + RetSQLName("SF2") + " SF2 "
	cSQL += CRLF + "JOIN " + RetSQLName("SA2") + " SA2 ON SA2.D_E_L_E_T_ = '' AND A2_COD = F2_CLIENTE AND A2_LOJA = F2_LOJA"
	cSQL += CRLF + "WHERE SF2.D_E_L_E_T_ = '' "
	cSQL += CRLF + "AND F2_YNOME = '' "
	cSQL += CRLF + "AND F2_TIPO IN ('B','D') "

	TCSQLExec(cSQL)

Return

Static Function filtrar(lRefresh,lPos,nOpcFiltro)

	Local cFilter       := ''

	Default lRefresh    := .T.
	Default lPos        := .F.
	Default nOpcFiltro  := 1

	cFilter             := txtfilter(nOpcFiltro)

	dbSelectArea('SC6')
	dbSetOrder(1)

	ordDescend(1,,.T.)

	IF nOpcFiltro = 1

		dbSetFilter({|| SC6->C6_FILIAL == cFilAnt .And. (SC6->(LEFT(C6_UM,2)) == 'TL' .Or. SC6->(LEFT(C6_UM,2)) == 'KG')}, cFilter)

		IF ValType(oMarkBrw) == 'O'
			oMarkBrw:UpdateBrowse(.T.)
		EndIF

	ElseIF nOpcFiltro = 2

		dbSetFilter({|| SC6->C6_FILIAL == cFilAnt .And. (SC6->(LEFT(C6_UM,2)) == 'TL' .Or. SC6->(LEFT(C6_UM,2)) == 'KG' .And. SC6->C6_CLI = cCliente)}, cFilter)

		IF ValType(oMarkBrw) == 'O'
			oMarkBrw:UpdateBrowse(.T.)
		EndIF

	EndIF

Return

Static Function fHeader

	Local aHeader[0]

	SX3->(dbSetOrder(1))
	SX3->(dbGoTop())
	SX3->(dbSeek("SC6"))

	While !SX3->(eof())	.And. SX3->X3_ARQUIVO = "SC6"

		aTam 		:= TamSX3(SX3->X3_CAMPO)

		IF X3Uso(SX3->X3_USADO)
			Aadd(aHeader,{AllTrim(SX3->(X3Titulo())),SX3->X3_CAMPO,SX3->X3_PICTURE,aTam[1],aTam[2],'',.T.,SX3->X3_TIPO,'',''})
		EndIF

		SX3->(dbSkip())

	Enddo

Return aHeader

Static Function fCols(nOpca)

	Local aCols[0]
	Local aAux      := Array(Len(aHeader) + 1)
	Local cCampo    := ''
	Local x
	Local cItem     := '01'

	Default nOpca  := 1

	IF nOpca = 1
		lSegPes := .F.
	ElseIF nOpca = 2
		lSegPes := .T.
	EndIF


	IF nOpca = 2 .Or. nOpca = 3

		cAliasSQL := getNextAlias()

		BeginSQL Alias cAliasSQL
            SELECT * FROM %Table:SC6% SC6
            WHERE SC6.%notdel%
            AND C6_FILIAL = %Exp:SC5->C5_FILIAL%
            AND C6_NUM = %Exp:SC5->C5_NUM%
            ORDER BY C6_ITEM
		EndSQL

		While .Not. (cAliasSQL)->(eof())

			cItem := (cAliasSQL)->C6_ITEM

			For x := 1 To Len(aHeader)

				cCampo      := AllTrim(aHeader[x,2])
				aAux[x]     := CriaVar(aHeader[x,2],.T.)

				Do Case
				Case cCampo == 'C6_ITEM'
					aAux[x] := (cAliasSQL)->C6_ITEM
				Case cCampo == 'C6_PRODUTO'
					aAux[x] := (cAliasSQL)->C6_PRODUTO
				Case cCampo == 'C6_UM'
					aAux[x] := (cAliasSQL)->C6_UM
				Case cCampo == 'C6_SEGUM'
					aAux[x] := (cAliasSQL)->C6_SEGUM
				Case cCampo == 'C6_DESCRI'
					aAux[x] := (cAliasSQL)->C6_DESCRI
				Case cCampo == 'C6_CLI'
					aAux[x] := (cAliasSQL)->C6_CLI
				Case cCampo == 'C6_LOJA'
					aAux[x] := (cAliasSQL)->C6_LOJA
				Case cCampo == 'C6_ENTREG'
					aAux[x] := ddatabase
				Case cCampo == 'C6_QTDVEN'
					aAux[x] := (cAliasSQL)->C6_QTDVEN
				Case cCampo == 'C6_YPESBAL'
					aAux[x] := (cAliasSQL)->C6_YPESBAL
				Case cCampo == 'C6_PRCVEN'
					aAux[x] := (cAliasSQL)->C6_PRCVEN
				Case cCampo == 'C6_VALOR'
					aAux[x] := (cAliasSQL)->C6_VALOR
				Case cCampo == 'C6_QTDLIB'
//                      aAux[x] := (cAliasSQL)->C6_QTDENT
				Case cCampo == 'C6_TES'
					aAux[x] := (cAliasSQL)->C6_TES
				Case cCampo == 'C6_LOCAL'
					aAux[x] := (cAliasSQL)->C6_LOCAL
				Case cCampo == 'C6_CF'
					aAux[x] := (cAliasSQL)->C6_CF
				Case cCampo == 'C6_PRUNIT'
					aAux[x] := (cAliasSQL)->C6_PRUNIT
				Case cCampo == 'C6_OPER'
					aAux[x] := '01'
				End

			Next

			aAux[Len(aHeader) + 1] := .F.
			aadd(aCols,aAux)

			aAux := Array(Len(aHeader) + 1)

			(cAliasSQL)->(dbSkip())

		Enddo

		(cAliasSQL)->(dbCloseArea())

		cItem := StrZero(Val(cItem) + 1,2)

	EndIF

	IF nOpca = 1 .Or. nOpca = 2

		For x := 1 To Len(aHeader)

			cCampo      := AllTrim(aHeader[x,2])
			aAux[x]     := CriaVar(aHeader[x,2],.T.)

			Do Case
			Case cCampo == 'C6_ITEM'
				aAux[x] := cItem
			Case cCampo == 'C6_PRODUTO'
				aAux[x] := SB1->B1_COD
			Case cCampo == 'C6_UM'
				aAux[x] := SB1->B1_UM
			Case cCampo == 'C6_SEGUM'
				aAux[x] := SB1->B1_SEGUM
			Case cCampo == 'C6_DESCRI'
				aAux[x] := SB1->B1_DESC
			Case cCampo == 'C6_CLI'
				aAux[x] := SA1->A1_COD
			Case cCampo == 'C6_LOJA'
				aAux[x] := SA1->A1_LOJA
			Case cCampo == 'C6_ENTREG'
				aAux[x] := ddatabase
			Case cCampo == 'C6_YPESBAL'
				nAux        := IIF(AllTrim(SB1->B1_UM) == 'TL',(nPeso - DA3->DA3_TARA) / 1000,nPeso - DA3->DA3_TARA)
				aAux[x]     := nAux
				//              M->C5_PESOL := IIF(lSegPes,nAux + M->C5_PESOL,nAux)
				//              M->C5_PBRUTO:= IIF(lSegPes,nAux + M->C5_PESOL,nAux + DA3->DA3_TARA)
			Case cCampo == 'C6_QTDVEN'
				nAux        := IIF(AllTrim(SB1->B1_UM) == 'TL',(nPeso - DA3->DA3_TARA) / 1000,nPeso - DA3->DA3_TARA)
				aAux[x]     := nAux
				//              M->C5_PESOL := IIF(lSegPes,nAux + M->C5_PESOL,nAux)
				//              M->C5_PBRUTO:= IIF(lSegPes,nAux + M->C5_PESOL,nAux + DA3->DA3_TARA)
			Case cCampo == 'C6_PRCVEN'
				aAux[x] := nPrcPes
			Case cCampo == 'C6_VALOR'
				aAux[x] := nVlrPes
				nVlrPes := nVlrPes
			Case cCampo == 'C6_QTDLIB'
//                  nAux    := IIF(AllTrim(SB1->B1_UM) == 'TL',(nPeso - DA3->DA3_TARA) / 1000,nPeso - DA3->DA3_TARA)            
//                  aAux[x] := nAux
			Case cCampo == 'C6_TES'
				aAux[x] := SF4->F4_CODIGO
			Case cCampo == 'C6_LOCAL'
				aAux[x] := SB1->B1_LOCPAD
			Case cCampo == 'C6_CF'
				aAux[x] := SF4->F4_CF
			Case cCampo == 'C6_PRUNIT'
				aAux[x] := nPrcPes
			Case cCampo == 'C6_OPER'
				aAux[x] := '01'
			End

		Next

		aAux[Len(aHeader) + 1] := .F.
		aadd(aCols,aAux)

	EndIF

	nPesoL := 0
	nPesoB := DA3->DA3_TARA

	For x := 1 To Len(aCols)

		cUm := AllTrim(GDFieldGet('C6_UM',x,.F.,aHeader,aCols))

		nPesoL += (GDFieldGet('C6_QTDVEN',x,.F.,aHeader,aCols) * IIF(cUm = 'TL',1000,1))
		nPesoB += (GDFieldGet('C6_QTDVEN',x,.F.,aHeader,aCols) * IIF(cUm = 'TL',1000,1))

	Next

	M->C5_PESOL     := nPesoL
	M->C5_PBRUTO    := nPesoB

Return aCols

//-- Programa para atualizacao de veiculo
Static Function updVeic

	IF Empty(cVeiculo)
		Return MsgStop('Veículo não informado.','Erro')
	EndIF

	IF nPeso = 0
		Return MsgStop('Peso não informado.','Erro')
	EndIF

	IF .Not. DA3->(dbSetOrder(1),dbSeek(xFilial('DA3')+cVeiculo))
		Return MsgStop('Veículo não encontrado.','Erro')
	EndIF

	IF .Not. MsgYesNo('Tara atual: ' + transform(DA3->DA3_TARA,"@E 999,999,999.9999") + CRLF + 'Nova tara: ' + transform(nPeso,"@E 999,999,999.9999") + CRLF + 'Confirma?','Atualização de TARA')
		Return
	EndIF

	DA3->(reclock("DA3",.F.),DA3_TARA := nPeso,msunlock())

	MsgInfo('Tara atualizada','Sucesso')

Return

//-- Programa para digitacao do peso
Static Function digPeso

	IF .Not. SX1->(dbSetOrder(1),dbSeek('APPFT001A ' + '01'))
		SX1->(reclock("SX1",.T.))
		SX1->X1_GRUPO	 	:= 'APPFT001A '
		SX1->X1_ORDEM 		:= '01'
		SX1->X1_PERGUNT		:= 'Peso?'
		SX1->X1_PERSPA		:= 'Peso?'
		SX1->X1_PERENG		:= 'Peso?'
		SX1->X1_VARIAVL		:= 'MV_CH1'
		SX1->X1_TIPO		:= 'N'
		SX1->X1_TAMANHO		:= 10
		SX1->X1_DECIMAL		:= 4
		SX1->X1_PRESEL		:= 0
		SX1->X1_GSC			:= 'G'
		SX1->X1_VALID		:= ''
		SX1->X1_VAR01		:= 'MV_PAR01'
		SX1->X1_F3			:= ''
		SX1->X1_PICTURE     := '@E 999,999.9999'
		SX1->(msunlock())
	EndIF

	IF Pergunte('APPFT001A ',.T.)
		nPeso           := MV_PAR01
		cPeso           := transform(nPeso,"@E 999,999.9999")
		oGet1:ctrlRefresh()
	EndIF

	getPreco()
	getValor()

	oGetA:ctrlRefresh()
	oGetB:ctrlRefresh()
	oGetC:ctrlRefresh()

Return

//-- Programa para captura do peso da balanca
/*/
	Abre a porta serial. Os parametros passados entre aspas sao (na ordem da direita para a esquerda):
	- Porta Serial
	- Velocida de transmissao em bps
	- Paridade s/n
	- Quantidade de bits de dados
	- Bits de parada

	======================
	Pedreira Lajinha
	======================
	Porta:      COM3
	Velocidade: 4800
	Paridade:   n
	Bits:       7
	StopBits:   1
	Essas informacoes dependem da configuracao do periferico, o padrao esta demonstrado no exempo acima.
/*/
Static Function getPeso(lTimer)

	Local cPorta    := getConfig('PORTA'        ,'COM4' )
	Local cVelocid  := getConfig('VELOCIDADE'   ,'1200' )
	Local cParidad  := getConfig('PARIDADE'     ,'N'    )
	Local cBits     := getConfig('BITS'         ,'7'    )
	Local cStopBits := getConfig('STOPBITS'     ,'1'    )
	Local cConfig   := cPorta + ":" + cVelocid + "," + cParidad + "," + cBits + "," + cStopBits //'COM1:4800,n,8,1'
	Local nHdl      := 0//fOpenPort('COM3:',cVelocid + ',' + cParidad + ',' + cBits + ',' + cStopBits + ',1000', FO_WRITE)
	Local lRet      := MsOpenPort(@nHdl, cConfig)
	Local cPeso     := '9999999'
	Local cTexto    := '9999999'

	Default lTimer  := .F.

	IF lTimer
		Conout('Executado a partir do timer')
	EndIF

	IF nHdl < 0
		lRet      := MsOpenPort(@nHdl, cConfig)
	Else
		lRet      := .T.
	EndIF

	IF .Not. lRet
		MsgStop('Falha ao conectar à balança','Erro')
		Return 0
	EndIF

	MsWrite(nHdl,CHR(5))

	Sleep(130)
	xx := MsRead(nHdl, @cTexto)
	Sleep(240)
	MsRead(nHdl, @cTexto)

	cAux := (SubStr(cTexto, At("0", cTexto) + 1, 7))

	IF isNumeric(cAux)
		cPeso := cAux
	Else
		cPeso := '0'
	EndIF

	MsClosePort(nHdl)

	IF Empty(cPeso) .Or. Val(cPeso) == 0
		cPeso := '0000000'
	EndIF

	nPeso := Val(cPeso)

	cDescPrd := posicione('SB1',1,xFilial('SB1')+cCodPrd,'B1_DESC')

	getPreco()
	getValor()

	oGetA:ctrlRefresh()
	oGetB:ctrlRefresh()
	oGetC:ctrlRefresh()

Return nPeso

Static Function getConfig(cConf,cDef)

	Local cTxtConf := 'PORTA:COM4' + CRLF + 'VELOCIDADE:1200' + CRLF + 'PARIDADE:N' + CRLF + 'BITS:7' + CRLF + 'STOPBITS:1'
	Local cBuffer  := ''
	Local cRetorno := ''
	Local nHdl     := 0

	Default cConf  := ''
	Default cDef   := ''

	IF Empty(cConf)
		Return cDef
	EndIF

	IF .not. File('C:\BALANCA\config_balanca.ini')

		IF .not. existDir('C:\BALANCA\')
			Makedir('C:\BALANCA\')
		EndIF

		MemoWrite('C:\BALANCA\config_balanca.ini',cTxtConf)

	EndIF

	nHdl := FT_FUSE('C:\BALANCA\config_balanca.ini')

	IF nHdl < 0
		Return cDef
	EndIF

	FT_FGOTOP()

	do Case
	Case cConf == 'PORTA'
		FT_FGOTOP()
	Case cConf == 'VELOCIDADE'
		FT_FSKIP()
	Case cConf == 'PARIDADE'
		FT_FSKIP(2)
	Case cConf == 'BITS'
		FT_FSKIP(3)
	Case cConf == 'STOPBITS'
		FT_FSKIP(4)
	End

	cBuffer  := FT_FREADLN()
	FT_FUSE()

	cRetorno := Substr(cBuffer,AT(':',cBuffer) + 1)
	cRetorno := IIF(Empty(cRetorno),cDef,cRetorno)

Return cRetorno

/*/
User Function M410INIC

	IF Type('N') <> 'N'
		Private N := 1
	EndIF

	A410MultT()
Return
/*/

Static function CheckNfe(cSerie,cNota)

	Local cIdEnt        := ""
	Local cURL          := PadR(GetNewPar("MV_SPEDURL","http://"),250)
	Local cRetNF        := "000"
	Local aParam        := Array(3)
	Local lUsaColab     := .F.
	Local cModalidade   := ""
	Local lCte          := .F.

	Private cError      := ""

	cIdent              := GetIdEnt()
	aParam[01]          := cSerie
	aParam[02]          := cNota
	aParam[03]          := cNota

	oWS:= WSNFeSBRA():New()
	oWS:cUSERTOKEN      := "TOTVS"
	oWS:cID_ENT         := cIdEnt
	oWS:_URL            := AllTrim(cURL)+"/NFeSBRA.apw"
	oWS:cIdInicial      := cSerie+cNota
	oWS:cIdFinal        := cSerie+cNota
	lOk                 := oWS:monitorFaixa()
	//oRetorno          := oWS:oWsMonitorFaixaResult
	oRetorno            := oWS:oWsMonitorFaixaResult:oWSMonitorNfe

	//StaticCall( SPEDNFE , getListBox , cIdEnt, cUrl, aParam, 1, "55", .F., .T., .F., .F.,lUsaColab )
	getListBox(cIdEnt, cUrl, aParam, 1, "55", .F., .T., .F., .F.,lUsaColab)

	aNotas  := {}
	aXml2   := {}
	aadd(aNotas,{})
	aadd(Atail(aNotas),.F.)
	aadd(Atail(aNotas),"S")
	aadd(Atail(aNotas),SF2->F2_EMISSAO)
	aadd(Atail(aNotas),SF2->F2_SERIE)
	aadd(Atail(aNotas),SF2->F2_DOC)
	aadd(Atail(aNotas),SF2->F2_CLIENTE)
	aadd(Atail(aNotas),SF2->F2_LOJA)


	If lOk

		If Type("oRetorno[1]:OWSErro:OWSLoteNfe")<>"U"

			//cRetNF    := oRetorno[1]:OWSErro:OWSLoteNfe[1]:cMsgRetNFe
			//Aviso("Atenção",oRetorno[1]:CRECOMENDACAO,{"OK"})

			cRetNF  := Subs((rtrim(oRetorno[1]:CRECOMENDACAO)) ,1,3)

			aXml2 := GetXMLNFE(cIdEnt,aNotas,@cModalidade,Iif(lCTE,"57",""))

			RecLock("SF2")
			SF2->F2_CHVNFE  := SubStr(NfeIdSPED(aXml2[1][2],"Id"),4)
			MsUnlock()

			IF Empty(SF2->F2_CHVNFE)
				MsgStop('Nota não transmitida')
			EndIF

			//MsgInfo(SF2->F2_CHVNFE,'Chave da Nota')

		Else

			Aviso("Atenção",oRetorno[1]:CRECOMENDACAO,{"OK"})
			cRetNF  := "000"

		EndIf

	Else

		cRetNF := iif( empty(getWscError(3)),getWscError(1),getWscError(3) )
		Aviso("Atenção",cRetNF,{"OK"})
		cRetNF := "000"

	EndIf

Return cRetNF


Static Function GetIdEnt

	Local aArea         := GetArea()
	Local cIdEnt        := ""
	Local cURL          := PadR(GetNewPar("MV_SPEDURL","http://"),250)
	Local oWs

	oWS := WsSPEDAdm():New()
	oWS:cUSERTOKEN := "TOTVS"
	oWS:oWSEMPRESA:cCNPJ       := IIF(SM0->M0_TPINSC==2 .Or. Empty(SM0->M0_TPINSC),SM0->M0_CGC,"")
	oWS:oWSEMPRESA:cCPF        := IIF(SM0->M0_TPINSC==3,SM0->M0_CGC,"")
	oWS:oWSEMPRESA:cIE         := SM0->M0_INSC
	oWS:oWSEMPRESA:cIM         := SM0->M0_INSCM
	oWS:oWSEMPRESA:cNOME       := SM0->M0_NOMECOM
	oWS:oWSEMPRESA:cFANTASIA   := SM0->M0_NOME
	oWS:oWSEMPRESA:cENDERECO   := FisGetEnd(SM0->M0_ENDENT)[1]
	oWS:oWSEMPRESA:cNUM        := FisGetEnd(SM0->M0_ENDENT)[3]
	oWS:oWSEMPRESA:cCOMPL      := FisGetEnd(SM0->M0_ENDENT)[4]
	oWS:oWSEMPRESA:cUF         := SM0->M0_ESTENT
	oWS:oWSEMPRESA:cCEP        := SM0->M0_CEPENT
	oWS:oWSEMPRESA:cCOD_MUN    := SM0->M0_CODMUN
	oWS:oWSEMPRESA:cCOD_PAIS   := "1058"
	oWS:oWSEMPRESA:cBAIRRO     := SM0->M0_BAIRENT
	oWS:oWSEMPRESA:cMUN        := SM0->M0_CIDENT
	oWS:oWSEMPRESA:cCEP_CP     := Nil
	oWS:oWSEMPRESA:cCP         := Nil
	oWS:oWSEMPRESA:cDDD        := Str(FisGetTel(SM0->M0_TEL)[2],3)
	oWS:oWSEMPRESA:cFONE       := AllTrim(Str(FisGetTel(SM0->M0_TEL)[3],15))
	oWS:oWSEMPRESA:cFAX        := AllTrim(Str(FisGetTel(SM0->M0_FAX)[3],15))
	oWS:oWSEMPRESA:cEMAIL      := UsrRetMail(RetCodUsr())
	oWS:oWSEMPRESA:cNIRE       := SM0->M0_NIRE
	oWS:oWSEMPRESA:dDTRE       := SM0->M0_DTRE
	oWS:oWSEMPRESA:cNIT        := IIF(SM0->M0_TPINSC==1,SM0->M0_CGC,"")
	oWS:oWSEMPRESA:cINDSITESP  := ""
	oWS:oWSEMPRESA:cID_MATRIZ  := ""
	oWS:oWSOUTRASINSCRICOES:oWSInscricao := SPEDADM_ARRAYOFSPED_GENERICSTRUCT():New()
	oWS:_URL := AllTrim(cURL)+"/SPEDADM.apw"

	If oWs:ADMEMPRESAS()
		cIdEnt  := oWs:cADMEMPRESASRESULT
	Else
		Aviso("SPED",IIf(Empty(GetWscError(3)),GetWscError(1),GetWscError(3)),{"Ok"},3)
	EndIf

	RestArea(aArea)

Return(cIdEnt)

User Function updfmpg

	msaguarde({|| updfmpg()},'Atualizando formas de pagamento','Aguarde')

Return

Static Function updfmpg

	SC5->(dbSetOrder(1),dbSeek('0101'))

	While .Not. SC5->(eof()) .And. SC5->C5_FILIAL = '0101'

		IF AllTrim(SC5->C5_TIPO) <> 'N'
			SC5->(dbSkip())
			Loop
		EndIF

		SC6->(dbSetOrder(1),dbSeek(SC5->(C5_FILIAL+C5_NUM)))

		IF Empty(SC6->C6_NOTA)
			SC5->(dbSkip())
			Loop
		EndIF

		IF .Not. SE1->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_SERIE+C6_NOTA)))
			SC5->(dbSkip())
			Loop
		EndIF

		IF Empty(SC5->C5_YFORMPG)

			IF .Not. Empty(SE1->E1_NUMBCO)
				SC5->(reclock('SC5',.F.),C5_YFORMPG := 'BOLETO',msunlock())
			ElseIF SE1->E1_SALDO = 0 .And. Empty(SE1->E1_RECIBO)
				SC5->(reclock('SC5',.F.),C5_YFORMPG := 'DINHEIRO',msunlock())
			ElseIF SE1->E1_SALDO <> SE1->E1_VALOR .And. .Not. Empty(SE1->E1_RECIBO)
				SC5->(reclock('SC5',.F.),C5_YFORMPG := 'DIVERSOS',msunlock())
			EndIF

			IF Empty(SC5->C5_YFORMPG)
				IF SA1->(dbSetOrder(1),dbSeek(xFilial('SA1')+SC5->(C5_CLIENTE+C5_LOJACLI)))
					IF .Not. Empty(SA1->A1_TIPPER)
						SC5->(reclock('SC5',.F.),C5_YFORMPG := 'FECHAMENTO',msunlock())
					EndIF
				EndIF
			EndIF

		EndIF

		SC5->(dbSkip())

	Enddo

	SC5->(dbSetOrder(1),dbSeek(cFilAnt))

Return

//-- Programa para uso como funcao de gatilho para calculo de campo de desconto
User Function AAPFT1G

	Local cCampo    := StrTran(AllTrim(ReadVar()),"M->","")
	Local nVlrDesc  := &(ReadVar())
	Local nPercent  := &(ReadVar())
	Local nValor    := gdfieldget('C6_PRUNIT') * gdfieldget('C6_QTDVEN')
	Local nQtdVen   := gdfieldget('C6_QTDVEN')
	Local nPreco    := 0
	Local nTotal    := 0

	IF .not. isInCallStack('U_APPFT001')
		Return .T.
	EndIF

	IF cCampo == 'C6_VALDESC'

		nPercent := (nVlrDesc / nValor) * 100
		nTotal   := nValor - nVlrDesc
		nPreco   := Round(nTotal / nQtdVen,4)
		gdfieldput('C6_PRCVEN',nPreco)
		gdfieldput('C6_VALOR' ,nTotal)

	ElseIF cCampo == 'C6_DESCONT'

		nVlrDesc := nValor * (nPercent / 100)
		nTotal   := nValor - nVlrDesc
		nPreco   := nTotal / nQtdVen
		gdfieldput('C6_PRCVEN',nPreco)
		gdfieldput('C6_VALOR' ,nTotal)

	EndIF

Return .T.

static function getListBox(cIdEnt, cUrl, aParam, nTpMonitor, cModelo, lCte, lMsg, lMDfe, lTMS,lUsaColab)

	local aLote			:= {}
	local aListBox			:= {}
	local aRetorno			:= {}
	local cId				:= ""
	local cProtocolo		:= ""
	local cRetCodNfe		:= ""
	local cAviso			:= ""
	local cSerie			:= ""
	local cNota			:= ""

	local nAmbiente		:= ""
	local nModalidade		:= ""
	local cRecomendacao	:= ""
	local cTempoDeEspera	:= ""
	local nTempomedioSef	:= ""
	local nX				:= 0


	local oOk				:= LoadBitMap(GetResources(), "ENABLE")
	local oNo				:= LoadBitMap(GetResources(), "DISABLE")

	local cTenConsInd		:= ""
	local cObsConsInd		:= ""

	default lUsaColab		:= .F.
	default lMsg			:= .T.
	default lCte			:= .F.
	default lMDfe		:= .F.
	default cModelo		:= IIf(lCte,"57",IIf(lMDfe,"58","55"))
	default lTMS			:= .F.

	if cModelo <> "65"
		lUsaColab := UsaColaboracao( IIf(lCte,"2",IIf(lMDFe,"5","1")) )
	endif

	if 	lUsaColab
		//processa monitoramento por tempo
		aRetorno := colNfeMonProc( aParam, nTpMonitor, cModelo, lCte, @cAviso, lMDfe, lTMS ,lUsaColab )
	else
		//processa monitoramento
		aRetorno := procMonitorDoc(cIdEnt, cUrl, aParam, nTpMonitor, cModelo, lCte, @cAviso)
	endif

	if empty(cAviso)

		for nX := 1 to len(aRetorno)

			cId				:= aRetorno[nX][1]
			cSerie			:= aRetorno[nX][2]
			cNota			:= aRetorno[nX][3]
			cProtocolo		:= aRetorno[nX][4]
			cRetCodNfe		:= aRetorno[nX][5]
			nAmbiente		:= aRetorno[nX][7]
			nModalidade	:= aRetorno[nX][8]
			cRecomendacao	:= aRetorno[nX][9]
			cTempoDeEspera:= aRetorno[nX][10]
			nTempomedioSef:= aRetorno[nX][11]
			aLote			:= aRetorno[nX][12]
			cTenConsInd		:= aRetorno[nX][15]

			if 	Len(aRetorno) >= 16
				cObsConsInd		:= aRetorno[nX][16]
			endif

			aadd(aListBox,{	IIF(empty(cProtocolo) .Or.  cRetCodNfe $ RetCodDene(),oNo,oOk),;
				cId,;
				IIF(nAmbiente == 1,'STR0056','STR0057'),;
				IIF(lUsaColab,IIF(nModalidade==1,'STR0058','STR0059'),IIf(nModalidade ==1 .Or. nModalidade == 4 .Or. nModalidade == 6,'STR0058','STR0059')),;
				cProtocolo,;
				cRecomendacao,;
				cTempoDeEspera,;
				nTempoMedioSef,;
				aLote,;
				cTenConsInd,;
				cObsConsInd;
				})
		next

		if Empty(aListBox) .and. lMsg .and. !lCte
			Aviso("SPED",'STR0106',{'STR0114'})
		endIf

	elseif !lCTe .And. lMsg
		aviso("SPED", cAviso,{'STR0114'},3)
	endif

return aListBox

Static Function fMenuDef()

	Local nPos       := 0
	Local aEntRelac  := {}
	Local aAtiv      := {}
	Local aAnotac    := {}

	Local aRotina2  := {{'STR0003',"A410Barra",0,3},;							   // "Incluir"
	{'STR0004',"A410Barra",0,4}}								// "Alterar"
	Local aRotina3  := {{ OemToAnsi('STR0005'),"A410Deleta"	,0,5,21,NIL},;
		{ OemToAnsi('STR0109'),"Ma410Resid",0,2,0,NIL}}			//"Residuo"

	Private aRotina := {	{	OemToAnsi('STR0001'),"AxPesqui"		,0,1,0 ,.F.},;		//"Pesquisar"
	{ OemToAnsi('STR0002'),"A410Visual"	,0,2,0 ,NIL},;		//"Visual"
	{ OemToAnsi('STR0003'),"A410Inclui"	,0,3,0 ,NIL},;		//"Incluir"
	{ OemToAnsi('STR0004'),"A410Altera"	,0,4,20,NIL},;		//"Alterar"
	{ OemToAnsi('STR0005'),IIf((Type("l410Auto") <> "U" .And. l410Auto),"A410Deleta",aRotina3),0,5,0,NIL},; // Excluir
	{ OemToAnsi('STR0006'),aRotina2 		,0,3,0 ,NIL},;		//"Cod.barra"
	{ OemToAnsi('STR0042'),"a410PCopia('SC5',SC5->(RecNo()),4)"	,0,6,0 ,NIL},;		//"Copia"
	{ OemToAnsi('STR0052'),"A410Devol('SC5',SC5->(RecNo()),4)"	,0,3,0 ,NIL},;		//"Dev. Compras"
	{ OemToAnsi('STR0095'),"Ma410PvNfs"	,0,2,0 ,NIL},;		//"Prep.Doc.Sa?a"
	{ OemToAnsi('STR0311'),"CTBC662", 0, 7, 0, Nil },; 		//"Tracker Cont?il"
	{ OemToAnsi('STR0032'),"A410Legend"	,0,1,0 ,.F.} }		//"Legenda"


	Aadd(aEntRelac, { 'STR0103', "MsDocument('SC5',SC5->(RecNo()),4)", 0, 4, 0, NIL })//"Conhecimento"

	If nModulo == 73

		Aadd(aEntRelac, { 'STR0243', "CRMA200('SC5')", 0, 8, 0, NIL })//"Privil?ios"

		aEntRelac := CRMXINCROT("SC5",aEntRelac)

		nPos := ASCAN(aEntRelac, { |x| IIF(ValType(x[2]) == "C", x[2] == "CRMA190Con()",Nil) })
		If nPos > 0
			ADD OPTION aRotina TITLE aEntRelac[nPos][1] ACTION aEntRelac[nPos][2] OPERATION 8  ACCESS 0//"Conectar"
			Adel(aEntRelac,nPos)
			Asize(aEntRelac,Len(aEntRelac)-1)
		EndIf

		nPos := ASCAN(aEntRelac, { |x|  IIF(ValType(x[2]) == "C", x[2] == "CRMA180()", Nil) })
		If nPos > 0
			ADD OPTION aAtiv   TITLE 'STR0253' ACTION "CRMA180(,,,3,,)" OPERATION 3  ACCESS 0 //"Nova Atividade"
			ADD OPTION aAtiv   TITLE 'STR0254' ACTION "CRMA180()" OPERATION 8  ACCESS 0 //"Todas as ATividades"
			aEntRelac[nPos][2] := aAtiv
		EndIf

		nPos := ASCAN(aEntRelac, { |x| IIF(ValType(x[2]) == "C", x[2] == "CRMA090()", Nil)})
		If nPos > 0
			ADD OPTION aAnotac   TITLE 'STR0255' ACTION "CRMA090(3)" OPERATION 3  ACCESS 0 //"Nova Anota?o"
			ADD OPTION aAnotac   TITLE 'STR0256' ACTION "CRMA090()" OPERATION 8  ACCESS 0 //"Todas as Anota?es"
			aEntRelac[nPos][2] := aAnotac
		EndIf
	EndIf

	Asort(aEntRelac,,,{ | x,y | y[1] > x[1] } )
	Aadd(aRotina, {'STR0257',aEntRelac	, 0 , 8 , 3 	, .T.	})//"Relacionadas"

//?????????????????????????????????????
//?erifica motivo de bloqueio por regra/verba                             ?
//?????????????????????????????????????
	If	SuperGetMv("MV_VEBLQRG", .F., .F.)
		aAdd(aRotina,{ OemToAnsi('STR0192') ,"BlqRegBrw",0,0,0 ,NIL} )		//"Blq. Regra"
	EndIf

	If ExistBlock("MA410MNU")
		ExecBlock("MA410MNU",.F.,.F.)
	EndIf

//PONTO DE ENTRADA para Incluir chamada de acao relacionada no menu do pedido
	If FindFunction("OGX225F") .AND. (SuperGetMV("MV_AGRUBS",.F.,.F.))
		aRotina := OGX225F(aRotina)
	End

Return(aRotina)
