#include 'totvs.ch'

/*/{Protheus.doc} User Function IMPFT006
    Funcao para impressao de faturamento em impressora de cupons nao fiscal.
    @type  User Function
    @author Klaus Wolfgram
    @since 13/12/2020
    @version 1.0
    /*/
    
User Function IMPFT006(cNumPed)

    Local oPrint    := fwMsPrinter():new("Fatura") 
    Local nLin      := 70
    Local nCol      := 30
    Local nAdd      := 40

    Local cNumero   := '999999'
    Local dData     := ddatabase
    
    Local cNomeCli  := ''
    Local cEndCli   := ''
    Local cTelCli   := ''

    Local aParcs    := array(0) //fnGetPars()

    Local x

    Local cProduto  := ''

    Local nTotal    := 0

    Default cNumPed := ''

    oPrint:setPortrait()
    oPrint:startPage()

    IF empty(cNumPed)
        SC5->(dbSetOrder(1),dbSeek((cArqSZ3)->(Z3_FILIAL+Z3_PEDIDO)))
        SC6->(dbSetOrder(1),dbSeek((cArqSZ3)->(Z3_FILIAL+Z3_PEDIDO)))
        SA1->(dbSetOrder(1),dbSeek(xFilial(alias(),SC6->C6_FILIAL)+SC6->(C6_CLI+C6_LOJA)))
    Else
        SC5->(dbSetOrder(1),dbSeek(xFilial(alias())+cNumPed))
        SC6->(dbSetOrder(1),dbSeek(SC5->(C5_FILIAL+C5_NUM)))
        SA1->(dbSetOrder(1),dbSeek(xFilial(alias(),SC6->C6_FILIAL)+SC6->(C6_CLI+C6_LOJA)))
    EndIF

    aParcs   := fnGetPars()
    ddata    := SC5->C5_EMISSAO
    cNomeCli := alltrim(SA1->A1_NOME)
    cNumero  := SC5->C5_NUM
    cEndCli  := alltrim(SA1->A1_END) + ', ' + alltrim(SA1->A1_MUN)
    cTelCli  := alltrim(SA1->A1_TEL)

    IF cFilAnt = '0101'
        oPrint:say(nLin,nCol,'LASTTRO MINERACAO LTDA', font(,,.T.,)); nLin += nAdd
    Else
        oPrint:say(nLin,nCol,'WR ENGENHARIA', font(,,.T.,)); nLin += nAdd
    EndIF  
      
    oPrint:say(nLin,nCol,'CNPJ: ' + transform(SM0->M0_CGC,"@R 99.999.999/9999-99"), font(,,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'EST SAO FRANCISCO, KM 4,5, AFONSO CLAUDIO-ES', font(,,,)); nLin += nAdd
    oPrint:say(nLin,nCol,'TELEFONE: (0XX27) 3735-1595 - (0XX27)99994-2526', font(,,,)); nLin += nAdd  
    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd     
    oPrint:say(nLin,nCol,'NOTA DE FATURAMENTO', font(,16,.T.,)); nLin += nAdd 
    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'DATA: ' + dtoc(ddata) + ' NUMERO: ' + cNumero, font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'DADOS DO CLIENTE', font(,16,.T.,)); nLin += nAdd 
    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'NOME: ' + cNomeCli, font(,,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'CIDADE: ' + cEndCli, font(,,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'FONE: ' + cTelCli, font(,,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'PRODUTOS', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'Descricao do Produto', font(,,.T.,)); nLin += nAdd
    cQuantidade := padr('Quantidade'    ,20)
    cUM         := padr('UM'            ,20)
    cValor      := padr('VALOR'         ,20)
    cTotal      := padr('VALOR TOTAL'   ,20)
    cLinha      := cQuantidade + cUM + cValor + cTotal
    oPrint:say(nLin,nCol,cLinha, font(,,.T.,)); nLin += nAdd
    cLinha := strTran(padr('',141)," ","-")
    oPrint:say(nLin,nCol,cLinha, font(,,,)); nLin += nAdd
    
    cAliasSQL := getNextAlias()

    BeginSQL Alias cAliasSQL
        SELECT 
        B1_DESC, C6_UM, C6_QTDVEN,C6_YPESBAL, C6_PRCVEN, C6_VALOR
        FROM %table:SC6% SC6
        JOIN %table:SB1% SB1 ON SB1.%notdel% AND B1_FILIAL = %exp:xFilial('SB1',SC6->C6_FILIAL)% AND B1_COD = C6_PRODUTO
        WHERE SC6.%notdel%
        AND C6_FILIAL = %exp:SC6->C6_FILIAL%
        AND C6_NUM = %exp:SC6->C6_NUM%
        ORDER BY C6_ITEM
    EndSQL

    nTotal              := 0

    While .not. (cAliasSQL)->(eof())

        cProduto        := (cAliasSQL)->(alltrim(B1_DESC))
        nPesoAux        := iif((cAliasSQL)->C6_YPESBAL > 0, (cAliasSQL)->C6_YPESBAL,(cAliasSQL)->C6_QTDVEN)
        cQuantidade     := padr(alltrim(transform(nPesoAux,"@E 999,999,999.9999")),20)
        cUM             := padr(alltrim((cAliasSQL)->C6_UM),25)
        cValor          := padr(alltrim(transform((cAliasSQL)->C6_PRCVEN,"@E 999,999,999.99")),25)
        cTotal          := padr(alltrim(transform((cAliasSQL)->C6_VALOR ,"@E 999,999,999.99")),25)
        cLinha          := cQuantidade + cUM + cValor + cTotal

        nTotal          += (cAliasSQL)->C6_VALOR

        oPrint:say(nLin,nCol,cProduto, font(,,.T.,)); nLin += nAdd    
        oPrint:say(nLin,nCol,cLinha  , font(,,,)); nLin += nAdd
        cLinha := strTran(padr('',141)," ","-")
        oPrint:say(nLin,nCol,cLinha  , font(,,,)); nLin += nAdd        

        (cAliasSQL)->(dbSkip())

    Enddo

    (cAliasSQL)->(dbCloseArea())

    oPrint:say(nLin,nCol,'TOTAL: ' + alltrim(transform(nTotal,"@E 999,999,999.99")), font(,,.T.,)); nLin += nAdd

    SC5->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_NUM)))

    oPrint:say(nLin,nCol,'FRETE: ' + alltrim(transform(SC5->C5_FRETE,"@E 999,999,999.99")), font(,,.T.,)); nLin += nAdd

    SE4->(dbSetOrder(1),dbSeek(xFilial('SE4',SC5->C5_FILIAL)+SC5->C5_CONDPAG))

    cDescCond := alltrim(SE4->E4_DESCRI)

    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'FINANCEIRO', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,cDescCond, font(,,.T.,)); nLin += nAdd 
    cLinha := strTran(padr('',141)," ","-")
    oPrint:say(nLin,nCol,cLinha  , font(,,,)); nLin += nAdd
    oPrint:say(nLin,nCol,'Parcela      Vencimento        Valor',font(,,.T.,)); nLin += nAdd
    cLinha := strTran(padr('',141)," ","-")
    oPrint:say(nLin,nCol,cLinha  , font(,,,)); nLin += nAdd

    For x := 1 To Len(aParcs)

        oPrint:say(nLin,nCol,aParcs[x,1] + '     ' + aParcs[x,2] + '     ' + aParcs[x,3]); nLin += nAdd

    Next
    
    nLin += nAdd

    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'DOCUMENTO NAO FISCAL', font(,16,.T.,)); nLin += (nAdd * 3)

    oPrint:say(nLin,nCol,'Ass.:__________________________________________', font(,16,.T.,))

    oPrint:endPage()
    oPrint:print()

Return

Static Function fnGetPars

    Local aParcs[0]
    Local cAliasSQL := getNextAlias()

    BeginSQL Alias cAliasSQL
        SELECT DISTINCT 
        E1_NUM, E1_PARCELA, E1_VENCREA, E1_VALOR 
        FROM %table:SE1% SE1
        JOIN %table:SD2% SD2 ON SD2.%notdel% AND D2_FILIAL = E1_FILIAL AND D2_SERIE = E1_PREFIXO AND D2_DOC = E1_NUM
        WHERE SE1.%notdel%
        AND D2_FILIAL = %exp:SC6->C6_FILIAL%
        AND D2_PEDIDO = %exp:SC6->C6_NUM%
        AND E1_TIPO   = 'NF'
        ORDER BY E1_NUM,E1_PARCELA
    EndSQL

    While .not. (cAliasSQL)->(eof())
        
        cNum    := (cAliasSQL)->(alltrim(E1_NUM) + ' ' + alltrim(E1_PARCELA))
        cData   := (cAliasSQL)->(dtoc(stod(E1_VENCREA)))
        cValor  := (cAliasSQL)->(transform(E1_VALOR,"@E 999,999,999.99"))
        
        aadd(aParcs,{cNum,cData,cValor})
        (cAliasSQL)->(dbSkip())
    Enddo

    (cAliasSQL)->(dbCloseArea())

Return aParcs

Static Function font(cFont,nTam,lNegrito,lItalico)

    Local oFont     := Nil

    Default cFont   := 'Arial'
    Default nTam    := 10
    Default lNegrito:= .F.
    Default lItalico:= .F.

    oFont           := tFont():new(cFont,,nTam,,lNegrito,,,,.T.,lItalico)

Return oFont
