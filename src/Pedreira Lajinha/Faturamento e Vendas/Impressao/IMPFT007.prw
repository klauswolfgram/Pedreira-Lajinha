#include 'totvs.ch'

/*/{Protheus.doc} IMPFT007
    Programa para impressao de pedido do resumo do fechamento diario.
    @type  User Function
    @author Klaus Wolfgram
    @since 14/12/2020
    @version 1.0
    /*/
User Function IMPFT007

    Private cPerg       := 'IMPFT003'
    Private cAliasSQL   := getNextAlias()

    fnUpdPer()

    IF .not. pergunte(cPerg)
        Return
    EndIF

    fnRptDef()    
    
Return

Static Function fnRptDef
	
    Local cReport 		:= cPerg
	Local cDesc			:= 'Resumo diario'
	Local cTitulo		:= 'Resumo diario'
	Local lPaisagem		:= .F.
	Local lTotInLine	:= .T. //-- Imprime celulas em linha
	Local lHeaderPage	:= .T. //-- Cabecalho da secao no topo da pagina
	Local lHeaderBreak	:= .T. //-- Imprime cabecalho na quebra da secao
	Local lPageBreak	:= .F. //-- Salta a pagina na mudanca de secao
	Local lLineBreak	:= .T. //-- Quebra a linha quando nao couber na secao
    Local bAction       := {||fnImpres()}

    Private oReport     := Nil
    Private oSection    := Nil
    Private oBreak      := Nil

	oReport := tReport():new(cReport,cTitulo,cPerg,bAction,cDesc,lPaisagem)	
	oReport:setLineHeight(25) 	//-- Altura da linha
	oReport:setEnvironmet(2) 	//-- Ambiente: 1 - Servidor, 2 - Cliente
	oReport:setDevice(2)		//-- Tipo de impressao: 1 - Arquivo, 2 - Impressora, 3 - Email, 4 - Planilha e 5 - html   
    oReport:hideParamPage()

    oSection := trSection():new(oReport,'Pedidos',cAliasSQL,,,,,lTotInLine,lHeaderPage,lHeaderBreak,lPageBreak,lLineBreak) 

	trCell():new(oSection,"C5_EMISSAO"	,cAliasSQL,"Emissao"		,,tamSX3('C5_EMISSAO'   )[1] + 4)
    trCell():new(oSection,"C5_YFORMPG"	,cAliasSQL,"Form. Pagto"    ,,tamSX3('C5_YFORMPG'   )[1] + 5)
	trCell():new(oSection,"A1_NOME"	    ,cAliasSQL,"Cliente"		,,tamSX3('A1_NOME'      )[1])
	trCell():new(oSection,"C5_NUM"	    ,cAliasSQL,"Pedido"		    ,,tamSX3('C5_NUM'	    )[1])
    trCell():new(oSection,"C6_VALOR"	,cAliasSQL,"Valor"		    ,,tamSX3('C6_VALOR'	    )[1])

    oBreak := trBreak():new(oSection,{||(cAliasSQL)->C5_YFORMPG},"Total Form. Pagto.",.F.)

    trFunction():new(oSection:Cell("C6_VALOR")	,NIL,"SUM"	,oBreak,NIL,NIL,NIL,.F.,.T.)

    oReport:printDialog()

Return

Static Function fnImpres

    Local cSQL := ''

    BeginSQL Alias cAliasSQL

        COLUMN C5_EMISSAO AS DATE

        SELECT 
        C5_EMISSAO,C5_TIPO,C5_YFORMPG, A1_NOME,C5_NUM, SUM(C6_VALOR) C6_VALOR
        FROM SC5010 SC5 
        JOIN SA1010 SA1 ON SA1.D_E_L_E_T_ = '' AND A1_COD = C5_CLIENTE AND A1_LOJA = C5_LOJACLI
        JOIN SC6010 SC6 ON SC6.D_E_L_E_T_ = '' AND C6_FILIAL = C5_FILIAL AND C6_NUM = C5_NUM
        WHERE SC5.D_E_L_E_T_ = ''
        AND C5_FILIAL = %Exp:xFilial('SC5')%
        AND C5_EMISSAO = %Exp:MV_PAR01%
        AND C5_TIPO = 'N'
        AND C6_UM  = 'TL'
        GROUP BY C5_EMISSAO,C5_TIPO,C5_YFORMPG, A1_NOME,C5_NUM
        ORDER BY 1,2,3

    EndSQL

    cSQL := getLastQuery()[2]

    oSection:print()

Return

Static Function fnUpdPer

    Local cSQL := ''

    cSQL += CRLF + "UPDATE " + RetSQLName('SC5')
    cSQL += CRLF + "SET C5_YFORMPG = 'FECHAMENTO' "
    cSQL += CRLF + "FROM " + RetSQLName('SC5') + " SC5 "
    cSQL += CRLF + "JOIN " + RetSQLName('SA1') + " SA1 ON A1_FILIAL = '" + xFilial('SA1') + "' AND A1_COD = C5_CLIENTE AND A1_LOJA = C5_LOJACLI AND SA1.D_E_L_E_T_ = '' "
    cSQL += CRLF + "WHERE SC5.D_E_L_E_T_ = '' "
    cSQL += CRLF + "AND C5_FILIAL = '" + xFilial('SC5') + "' "
    cSQL += CRLF + "AND C5_TIPO = 'N' "
    cSQL += CRLF + "AND C5_YFORMPG = '' "
    cSQL += CRLF + "AND A1_TIPPER <> '' "

    IF TCSQLExec(cSQL) < 0
        conout('ERRO UPDATE FECHAMENTO')
        conout(tcSQLError())
    EndIF    

Return
