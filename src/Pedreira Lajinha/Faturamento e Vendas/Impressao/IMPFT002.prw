#include 'totvs.ch'

/*/{Protheus.doc} User Function IMPFT001
    Funcao para impressao de faturamento em impressora de cupons nao fiscal.
    @type  User Function
    @author Klaus Wolfgram
    @since 13/12/2020
    @version 1.0
    /*/
    
User Function IMPFT002(cNumPed)

    Local oPrint    := FWMsPrinter():New("Fatura") 
    Local nLin      := 70
    Local nCol      := 30
    Local nAdd      := 40

    Local cNumero   := '999999'
    Local dData     := ddatabase
    
    Local cNomeCli  := ''
    Local cEndCli   := ''
    Local cTelCli   := ''

//  Local aItens    := getItens()
    Local aParcs    := getParcs()

    Local x

    Local cProduto  := ''
//  Local cItem     := ''

    Local nTotal    := 0

    Default cNumPed := ''

    oPrint:setPortrait()
    oPrint:startPage()

    IF Empty(cNumPed)
        SC5->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_NUM)))
        SA1->(dbSetOrder(1),dbSeek(xFilial('SA1')+SC6->(C6_CLI+C6_LOJA)))
    Else
        SC6->(dbSetOrder(1),dbSeek(SC5->(C5_FILIAL+C5_NUM)))
        SA1->(dbSetOrder(1),dbSeek(xFilial('SA1')+SC6->(C6_CLI+C6_LOJA)))
    EndIF

    ddata := SC5->C5_EMISSAO
    cNomeCli := AllTrim(SA1->A1_NOME)
    cNumero  := SC5->C5_NUM
    cEndCli  := AllTrim(SA1->A1_END) + ', ' + AllTrim(SA1->A1_MUN)
    cTelCli  := AllTrim(SA1->A1_TEL)

    IF cFilAnt = '0101'
        oPrint:say(nLin,nCol,'LASTTRO MINERACAO LTDA', font(,,.T.,)); nLin += nAdd
    Else
        oPrint:say(nLin,nCol,'WR ENGENHARIA', font(,,.T.,)); nLin += nAdd
    EndIF  
      
    oPrint:say(nLin,nCol,'CNPJ: ' + Transform(SM0->M0_CGC,"@R 99.999.999/9999-99"), font(,,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'EST SAO FRANCISCO, KM 4,5, AFONSO CLAUDIO-ES', font(,,,)); nLin += nAdd
    oPrint:say(nLin,nCol,'TELEFONE: (0XX27) 3735-1595 - (0XX27)99994-2526', font(,,,)); nLin += nAdd  
    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd     
    oPrint:say(nLin,nCol,'NOTA DE FATURAMENTO', font(,16,.T.,)); nLin += nAdd 
    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'DATA: ' + DTOC(ddata) + ' NUMERO: ' + cNumero, font(,16,.T.,)); nLin += nAdd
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
    cQuantidade := PADR('Quantidade'    ,20)
    cUM         := PADR('UM'            ,20)
    cValor      := PADR('VALOR'         ,20)
    cTotal      := PADR('VALOR TOTAL'   ,20)
    cLinha      := cQuantidade + cUM + cValor + cTotal
    oPrint:say(nLin,nCol,cLinha, font(,,.T.,)); nLin += nAdd
    cLinha := StrTran(PADR('',141)," ","-")
    oPrint:say(nLin,nCol,cLinha, font(,,,)); nLin += nAdd
    
    cAliasSQL := getNextAlias()

    BeginSQL Alias cAliasSQL
        SELECT 
        B1_DESC, C6_UM, C6_QTDVEN,C6_YPESBAL, C6_PRCVEN, C6_VALOR
        FROM %Table:SC6% SC6
        JOIN %Table:SB1% SB1 ON SB1.%notdel% AND B1_FILIAL = %Exp:xFilial('SB1',SC6->C6_FILIAL)% AND B1_COD = C6_PRODUTO
        WHERE SC6.%notdel%
        AND C6_FILIAL = %Exp:SC6->C6_FILIAL%
        AND C6_NUM = %Exp:SC6->C6_NUM%
        ORDER BY C6_ITEM
    EndSQL

    nTotal              := 0

    While .Not. (cAliasSQL)->(eof())

        cProduto        := (cAliasSQL)->(AllTrim(B1_DESC))
        nPesoAux        := IIF((cAliasSQL)->C6_YPESBAL > 0, (cAliasSQL)->C6_YPESBAL,(cAliasSQL)->C6_QTDVEN)
        cQuantidade     := PADR(AllTrim(Transform(nPesoAux,"@E 999,999,999.9999")),20)
        cUM             := PADR(AllTrim((cAliasSQL)->C6_UM),25)
        cValor          := PADR(AllTrim(Transform((cAliasSQL)->C6_PRCVEN,"@E 999,999,999.99")),25)
        cTotal          := PADR(AllTrim(Transform((cAliasSQL)->C6_VALOR ,"@E 999,999,999.99")),25)
        cLinha          := cQuantidade + cUM + cValor + cTotal

        nTotal          += (cAliasSQL)->C6_VALOR

        oPrint:say(nLin,nCol,cProduto, font(,,.T.,)); nLin += nAdd    
        oPrint:say(nLin,nCol,cLinha  , font(,,,)); nLin += nAdd
        cLinha := StrTran(PADR('',141)," ","-")
        oPrint:say(nLin,nCol,cLinha  , font(,,,)); nLin += nAdd        

        (cAliasSQL)->(dbSkip())

    Enddo

    (cAliasSQL)->(dbCloseArea())

    oPrint:say(nLin,nCol,'TOTAL: ' + AllTrim(Transform(nTotal,"@E 999,999,999.99")), font(,,.T.,)); nLin += nAdd

    SC5->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_NUM)))

    oPrint:say(nLin,nCol,'FRETE: ' + AllTrim(Transform(SC5->C5_FRETE,"@E 999,999,999.99")), font(,,.T.,)); nLin += nAdd

    SE4->(dbSetOrder(1),dbSeek(xFilial('SE4',SC5->C5_FILIAL)+SC5->C5_CONDPAG))

    cDescCond := AllTrim(SE4->E4_DESCRI)

    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'FINANCEIRO', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,'===============================================', font(,16,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,cDescCond, font(,,.T.,)); nLin += nAdd 
    cLinha := StrTran(PADR('',141)," ","-")
    oPrint:say(nLin,nCol,cLinha  , font(,,,)); nLin += nAdd
    oPrint:say(nLin,nCol,'Parcela      Vencimento        Valor',font(,,.T.,)); nLin += nAdd
    cLinha := StrTran(PADR('',141)," ","-")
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

Static Function getParcs

    Local aParcs[0]
    Local cAliasSQL := getNextAlias()

    BeginSQL Alias cAliasSQL
        SELECT * FROM %Table:SE1% SE1
        WHERE SE1.%notdel%
        AND E1_FILIAL = %Exp:SC6->C6_FILIAL%
        AND E1_PREFIXO = %Exp:SC6->C6_SERIE%
        AND E1_NUM = %Exp:SC6->C6_NOTA%
        AND E1_TIPO = 'NF'
        ORDER BY E1_PARCELA
    EndSQL

    While .Not. (cAliasSQL)->(eof())
        cNum    := (cAliasSQL)->(Alltrim(E1_NUM) + ' ' + AllTrim(E1_PARCELA))
        cData   := (cAliasSQL)->(DTOC(STOD(E1_VENCREA)))
        cValor  := (cAliasSQL)->(cValToChar(E1_VALOR))
        aadd(aParcs,{cNum,cData,cValor})
        (cAliasSQL)->(dbSkip())
    Enddo

    (cAliasSQL)->(dbCloseArea())

    /*/
    aadd(aParcs,{'999999/1','01/01/49','999.99'})
    aadd(aParcs,{'999999/2','01/01/49','999.99'})
    aadd(aParcs,{'999999/3','01/01/49','999.99'})
    /*/

Return aParcs

Static Function getItens

    Local aItens[0]

    aadd(aItens,{'BRITA 0'    ,'TL','28.39','35.00','993.65'   })
    aadd(aItens,{'BRITA 1'    ,'TL','28.39','36.00','1022.04'  })
    aadd(aItens,{'PO DE BRITA','TL','28.39','25.00','709.75'   })

Return aItens

Static Function font(cFont,nTam,lNegrito,lItalico)

    Local oFont     := Nil

    Default cFont   := 'Arial'
    Default nTam    := 10
    Default lNegrito:= .F.
    Default lItalico:= .F.

    oFont           := TFont():New(cFont,,nTam,,lNegrito,,,,.T.,lItalico)

Return oFont
