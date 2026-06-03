#include 'totvs.ch'

/*/{Protheus.doc} User Function IMPFT003
    Programa para impressao de pedido do resumo do fechamento diario.
    @type  User Function
    @author Klaus Wolfgram
    @since 14/12/2020
    @version 1.0
    /*/
User Function IMPFT003

    Private cPerg       := 'IMPFT003'
    Private cAliasSQL   := getNextAlias()

    updper()
    
    fperguntas()

    IF .Not. Pergunte(cPerg)
        Return
    EndIF

    reportdef()    
    
Return

Static Function reportdef
	
    Local cReport 		:= cPerg
	Local cDesc			:= 'Resumo diario'
	Local cTitulo		:= 'Resumo diario'
	Local lPaisagem		:= .F.
	Local lTotInLine	:= .T. //-- Imprime celulas em linha
	Local lHeaderPage	:= .T. //-- Cabecalho da secao no topo da pagina
	Local lHeaderBreak	:= .T. //-- Imprime cabecalho na quebra da secao
	Local lPageBreak	:= .F. //-- Salta a pagina na mudanca de secao
	Local lLineBreak	:= .T. //-- Quebra a linha quando nao couber na secao
    Local bAction       := {||fimprimir()}

    Private oReport     := Nil
    Private oSection    := Nil
    Private oBreak      := Nil

	oReport := TReport():New(cReport,cTitulo,cPerg,bAction,cDesc,lPaisagem)	
	oReport:setLineHeight(25) 	//-- Altura da linha
	oReport:setEnvironmet(2) 	//-- Ambiente: 1 - Servidor, 2 - Cliente
	oReport:setDevice(2)		//-- Tipo de impressao: 1 - Arquivo, 2 - Impressora, 3 - Email, 4 - Planilha e 5 - html   
    oReport:hideParamPage()

    oSection := TRSection():New(oReport,'Pedidos',cAliasSQL,,,,,lTotInLine,lHeaderPage,lHeaderBreak,lPageBreak,lLineBreak) 

	TRCell():New(oSection,"C5_EMISSAO"	,cAliasSQL,"Emissao"		,,TamSX3('C5_EMISSAO'   )[1] + 4)
    TRCell():New(oSection,"C5_YFORMPG"	,cAliasSQL,"Form. Pagto"    ,,TamSX3('C5_YFORMPG'   )[1] + 5)
	TRCell():New(oSection,"A1_NOME"	    ,cAliasSQL,"Cliente"		,,TamSX3('A1_NOME'      )[1])
	TRCell():New(oSection,"C5_NUM"	    ,cAliasSQL,"Pedido"		    ,,TamSX3('C5_NUM'	    )[1])
    TRCell():New(oSection,"C6_VALOR"	,cAliasSQL,"Valor"		    ,,TamSX3('C6_VALOR'	    )[1])

    oBreak := TRBreak():New(oSection,{||(cAliasSQL)->C5_YFORMPG},"Total Form. Pagto.",.F.)

    TRFunction():New(oSection:Cell("C6_VALOR")	,NIL,"SUM"	,oBreak,NIL,NIL,NIL,.F.,.T.)

    oReport:printDialog()

Return

Static Function fimprimir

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

Static Function fperguntas

    IF .Not. SX1->(dbSetOrder(1),dbSeek('IMPFT003  ' + '01'))
        SX1->(reclock("SX1",.T.))
			SX1->X1_GRUPO	 	:= 'IMPFT003  '
			SX1->X1_ORDEM 		:= '01'
			SX1->X1_PERGUNT		:= 'Data?'
			SX1->X1_PERSPA		:= 'Data?'
			SX1->X1_PERENG		:= 'Data?'
			SX1->X1_VARIAVL		:= 'MV_CH1'
			SX1->X1_TIPO		:= 'D'
			SX1->X1_TAMANHO		:= 8
			SX1->X1_DECIMAL		:= 0
			SX1->X1_PRESEL		:= 0
			SX1->X1_GSC			:= 'G'
			SX1->X1_VALID		:= ''
			SX1->X1_VAR01		:= 'MV_PAR01'
			SX1->X1_F3			:= ''
            SX1->X1_PICTURE     := ''
        SX1->(msunlock())
    EndIF

Return

Static Function updper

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
        Conout('ERRO UPDATE FECHAMENTO')
        Conout(TCSQLError())
    EndIF    

Return
