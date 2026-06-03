#include 'totvs.ch'

/*/{Protheus.doc} User Function IMPFT004
    Relatorio de impressao de orcamento
    @type User Function
    @author Klaus Wolfgram
    @since 29/01/2021
    @version 1.0
    /*/

User Function IMPFT004

    IF select('SCJ') < 0
        Return
    EndIF     
    
    fnReport()

Return

Static Function fnReport

    Private oPrint  := tmsPrinter():new(oemtoansi("Impressão de Orçamento"))

    IF .Not. oPrint:setup()
        Return
    EndIF

    oPrint:setportrait()    

    msaguarde({|| fnImpres()},'Gerando...','Aguarde...')

Return

Static Function fnImpres

    Local oFontP  := tFont():new("Courier New",12,12,,.F.,,,,.F.,.F.)
	Local oFontPN := tFont():new("Courier New",12,12,,.T.,,,,.F.,.F.)
	Local oFontMN := tFont():new("Courier New",16,16,,.T.,,,,.F.,.F.)
	Local oFontGN := tFont():new("Courier New",20,20,,.T.,,,,.F.,.F.)
    Local cArqBmp := '\system\lglr' + cEmpAnt + cFilAnt + '.bmp'
    Local cArqLogo:= 'C:\Temp\lglr' + cEmpAnt + cFilAnt + '.bmp'
    Local aArrFil := fwArrFilAtu()
    Local cNomeEmp:= iif(empty(oemtoansi(aArrFil[17])),'Pedreira Lajinha',oemtoansi(aArrFil[17]))
    Local x

    Private nLinha := 10
    Private nTamLi := 45
    Private nLimite:= 2900
    Private nColMax:= 2300

    //-- Inicia a pagina de impressao
    oPrint:startpage()

    //-- Imprime o cabecalho
    oPrint:box(0100,0100,400,nColMax)

    //-- Logomarca
    CpyS2T(cArqBmp,'C:\Temp\')
    oPrint:saybitmap(0110,0110,cArqLogo,200,200)

    oPrint:say(0140,0400,cNomeEmp                                             ,oFontGN)
    oPrint:say(0210,0400,oemtoansi('Orçamento...: ' + SCJ->CJ_NUM)            ,ofontMN)
    oPrint:say(0260,0400,oemtoansi('Emissao.....: ' + dtoc(SCJ->CJ_EMISSAO))  ,oFontMN)
    oPrint:say(0310,0400,oemtoansi('Vencimento..: ' + dtoc(SCJ->CJ_VALIDA ))  ,oFontMN)

    oPrint:line(0450,0100,0450,nColMax); nLinha := 500

    cCNPJ       := transform(SM0->M0_CGC,"@R 99.999.999/9999-99")
    cEmail      := iif(SCJ->CJ_FILIAL = '0101','vendas@pedreiralajinha.com.br','construtorawer@gmail.com')
    cTelefone   := transform(SM0->M0_TEL,"@R (99) 9999-9999")
    cEndEmp     := alltrim(SM0->M0_ENDENT) + ', ' + alltrim(SM0->M0_BAIRENT) + ', ' + alltrim(SM0->M0_CIDENT) + '/' + alltrim(SM0->M0_ESTENT)
    cCondPag    := posicione('SE4',1,xFilial('SE4')+SCJ->CJ_CONDPAG,'E4_DESCRI')
    cVendedor   := ''
    cObs        := ''

    IF SCJ->(fieldpos('CJ_VEND1')) > 0
        cVendedor   := posicione('SA3',1,xFilial('SA3')+SCJ->CJ_VEND1,'A3_NOME')
    EndIF

    IF SCJ->(fieldpos('CJ_YOBS')) > 0
        cObs        := SCJ->CJ_YOBS
    EndIF

    oPrint:say(nLinha,0100,cNomeEmp                       ,oFontPN); nLinha += nTamLi
    oPrint:say(nLinha,0100,'Cond. Pagto.: ' + cCondPag    ,oFontPN); nLinha += nTamLi
    oPrint:say(nLinha,0100,'Vendedor....: ' + cVendedor   ,oFontPN); nLinha += nTamLi
    oPrint:say(nLinha,0100,'Telefone....: ' + cTelefone   ,oFontPN)
    oPrint:say(nLinha,1000,'Email.......: ' + cEmail      ,oFontPN); nLinha += nTamLi
    oPrint:say(nLinha,0100,'CNPJ........: ' + cCNPJ       ,ofontPN)
    oPrint:say(nLinha,1000,'Insc.Est....: ' + SM0->M0_INSC,oFontPN); nLinha += nTamLi
    oPrint:say(nLinha,0100,'Endereço....: ' + cEndEmp     ,oFontPN); nLinha += (nTamLi * 2)

    oPrint:line(nLinha,0100,nLinha,nColMax); nLinha += nTamLi

    IF empty(SCJ->CJ_CLIENTE)
        SUS->(dbSetOrder(1),dbSeek(xFilial('SUS') + SCJ->(CJ_PROSPE+CJ_LOJPRO)))
        cCliente := SUS->(US_COD + '/' + US_LOJA + ' - ' + US_NOME)
        cEndereco:= alltrim(SUS->US_END) + ', ' + alltrim(SUS->US_BAIRRO) 
        cFone    := iif(empty(SUS->US_DDD),SUS->US_TEL,SUS->('(' + US_DDD + ') ' + US_TEL))
        cEmail   := lower(alltrim(SUS->US_EMAIL))
    Else
        SA1->(dbSetOrder(1),dbSeek(xFilial('SA1') + SCJ->(CJ_CLIENTE+CJ_LOJA)))
        cCliente := SA1->(A1_COD + '/' + A1_LOJA + ' - ' + A1_NOME)
        cEndereco:= alltrim(SA1->A1_END) + ', ' + alltrim(SA1->A1_BAIRRO)
        cFone    := iif(empty(SA1->A1_DDD),SA1->A1_TEL,SA1->('(' + A1_DDD + ') ' + A1_TEL))
        cEmail   := lower(alltrim(SA1->A1_EMAIL))
    EndIF

    oPrint:say(nLinha,0100,oemtoansi('Cliente.....: ' + cCliente ),oFontPN); nLinha += nTamLi
    oPrint:say(nLinha,0100,oemtoansi('Endereço....: ' + cEndereco),oFontPN); nLinha += nTamLi
    oPrint:say(nLinha,0100,oemtoansi('Telefone....: ' + cFone    ),oFontPN); nLinha += nTamLi
    oPrint:say(nLinha,0100,oemtoansi('Email.......: ' + cEmail   ),oFontPN); nLinha += (nTamLi * 2)

    oPrint:line(nLinha,0100,nLinha,nColMax); nLinha += nTamLi

    oPrint:say(nLinha,0100,oemtoansi('OBSERVAÇÔES'),oFontGN); nLinha += (nTamLi * 2)

    For x := 1 To mlCount(SCJ->CJ_YOBS,80)

        oPrint:say(nLinha,0100,memoline(SCJ->CJ_YOBS,80,x),oFontPN); nLinha += nTamLi

        IF x = mlCount(SCJ->CJ_YOBS,80)
            nLinha += nTamLi
        EndIF    

    Next

    oPrint:line(nLinha,0100,nLinha,nColMax); nLinha += nTamLi

    oPrint:say(nLinha,0100,oemtoansi('PRODUTOS'),oFontGN); nLinha += (nTamLi * 2)

    oPrint:say(nLinha,0100,oemtoansi('IT'     ),oFontPN)
    oPrint:say(nLinha,0200,oemtoansi('CODIGO' ),oFontPN)
    oPrint:say(nLinha,0440,oemtoansi('Unid.'  ),oFontPN)
    oPrint:say(nLinha,0590,oemtoansi('DESCR.' ),oFontPN)
    oPrint:say(nLinha,1370,oemtoansi('ENTREGA'),oFontPN)
    oPrint:say(nLinha,1720,oemtoansi('QUANT'  ),oFontPN)
    oPrint:say(nLinha,1950,oemtoansi('VALOR'  ),oFontPN)
    oPrint:say(nLinha,2200,oemtoansi('TOTAL'  ),oFontPN)

    nLinha += nTamLi

    SCK->(dbSetOrder(1),dbSeek(SCJ->(CJ_FILIAL+CJ_NUM)))

    nQtdTotal := 0
    nVlrTotal := 0

    While .Not. SCK->(eof()) .And. SCK->(CK_FILIAL+CK_NUM) == SCJ->(CJ_FILIAL+CJ_NUM)

        cQtd := cValToChar(SCK->CK_QTDVEN)
        cPrc := alltrim(transform(SCK->CK_PRCVEN,"@E 999,999.99"))
        cVlr := alltrim(transform(SCK->CK_VALOR ,"@E 999,999,999.99"))
        cEntrega := dtoc(SCK->CK_ENTREG)

        oPrint:say(nLinha,0100,SCK->CK_ITEM     ,oFontP)
        oPrint:say(nLinha,0200,SCK->CK_PRODUTO  ,oFontP)
        oPrint:say(nLinha,0440,SCK->CK_UM       ,oFontP)
        oPrint:say(nLinha,0590,SCK->CK_DESCRI   ,oFontP)
        oPrint:say(nLinha,1370,cEntrega         ,oFontP)
        oPrint:say(nLinha,1720,cQtd             ,oFontP)
        oPrint:say(nLinha,1950,cPrc             ,oFontP)
        oPrint:say(nLinha,2200,cVlr             ,oFontP)

        nQtdTotal += SCK->CK_QTDVEN
        nVlrTotal += SCK->CK_VALOR

        nLinha += nTamLi

        IF nLinha > nLimite
            oPrint:endpage()
            nLinha:= 100
            oPrint:startpage()
        EndIF    

        SCK->(dbSkip())

    Enddo

    IF nLinha <> 100
        nLinha += nTamLi
    EndIF    

    IF nLinha > nLimite - 100
        oPrint:endpage()
        nLinha:= 100
        oPrint:startpage()
    Else
        nLinha := nLimite - 100
    EndIF 
    
    oPrint:line(nLinha,100,nLinha,nColMax)
    nLinha += nTamLi
    
    cVlr := alltrim(transform(nVlrTotal ,"@E 999,999,999.99"))

    oPrint:say(nLinha,0100,'TOTAL...:',oFontPN)
    oPrint:say(nLinha,2200,cVlr       ,oFontPN)

    oPrint:preview()

Return
