#include 'totvs.ch'

/*/{Protheus.doc} User Function IMPFT001
    Funcao auxiliar para impressao do pedido de vendas por impressora termica.
    @type  User Function
    @author Klaus Wolfgram
    @since 10/11/2020
    @version 1.0
    @param cPlaca       , Caracter  , Placa do veiculo.
    @param cCliente     , Caracter  , Nome do cliente.
    @param cItem        , Caracter  , Descricao do produto.
    @param nTara        , Numeric   , Peso tara do veiculo.
    @param nPesoB       , Numeric   , Peso bruto do veiculo.
    @param nPesoL       , Numeric   , Peso liquido do veiculo.
    @param nVol         , Numeric   , Quantidade de volumes.
    @param cMotorista   , Caracter  , Nome do motorista.
    /*/

User Function IMPFT001(cPlaca,cIdCli,cItem,nTara,nPesoB,nPesoL,nVol,cMotorista)

    Default cPlaca      := 'AAA-9999'
    Default cCodCli     := 'NOME DO CLIENTE'
    Default cItem       := 'DESCRICAO DO PRODUTO'
    Default nTara       := 9999.99
    Default nPesoB      := 19999.99
    Default nPesoL      := 10000.00
    Default nVol        := 0.00
    Default cMotorista  := 'NOME DO MOTORISTA'  

    SC5->(dbSetOrder(1),dbSeek(SC6->(C6_FILIAL+C6_NUM)))
    SA1->(dbSetOrder(1),dbSeek(xFilial('SA1')+SC6->(C6_CLI+C6_LOJA)))
    DA3->(dbSetOrder(1),dbSeek(xFilial('DA3')+SC5->C5_VEICULO))
    DA4->(dbSetOrder(1),dbSeek(xFilial('DA4')+DA3->DA3_MOTORI))
    SB1->(dbSetOrder(1),dbSeek(xFilial('SB1')+SC6->C6_PRODUTO))

    cPlaca              := Transform(AllTrim(DA3->DA3_PLACA),"@R ###-####")
    cIdCli              := AllTrim(SA1->A1_NOME)
    cItem               := Posicione('SB1',1,xFilial('SB1')+SC6->C6_PRODUTO,'AllTrim(B1_DESC)')
    nTara               := DA3->DA3_TARA / 1000
    nPesoAux            := IIF(SC6->C6_YPESBAL > 0, SC6->C6_YPESBAL,SC6->C6_QTDVEN)
    nPesoB              := ((nPesoAux * 1000) + DA3->DA3_TARA) / 1000
    nPesoL              := nPesoAux
    nVol                := IIF(SB1->B1_YVOLUME > 0,nPesoAux * SB1->B1_YVOLUME,1)
    cMotorista          := AllTrim(DA4->DA4_NOME)

    imprimir(cPlaca,cIdCli,cItem,nTara,nPesoB,nPesoL,nVol,cMotorista)    
    
Return 

Static Function font(cFont,nTam,lNegrito,lItalico)

    Local oFont     := Nil

    Default cFont   := 'Arial'
    Default nTam    := 10
    Default lNegrito:= .F.
    Default lItalico:= .F.

    oFont           := TFont():New(cFont,,nTam,,lNegrito,,,,.T.,lItalico)

Return oFont

Static Function Imprimir(cPlaca,cIdCli,cItem,nTara,nPesoB,nPesoL,nVol,cMotorista)

    Local oPrint    := FWMsPrinter():New("Pedido") 
    Local nLin      := 70
    Local nCol      := 30
    Local nAdd      := 40
    Local cTexto    := ''

    oPrint:setPortrait()
    oPrint:startPage()

    IF cFilAnt = '0101'
        oPrint:say(nLin,nCol,'LASTTRO MINERACAO LTDA', font(,,.T.,)); nLin += (nAdd * 2)
    Else
        oPrint:say(nLin,nCol,'WR ENGENHARIA', font(,,.T.,)); nLin += (nAdd * 2)
    EndIF

    oPrint:say(nLin,nCol,'CNPJ: ' + Transform(SM0->M0_CGC,"@R 99.999.999/9999-99"), font(,,.T.,)); nLin += nAdd
    oPrint:box(nLin,nCol,nLin + 150,nCol + 550, "-6") //Box Placa
    oPrint:say(nLin + 30,nCol + 10,'Placa',font(,,.T.,))
    oPrint:say(nLin + 70,nCol + 10,cPlaca ,font(,,,)); nLin += 150; nLin += nAdd 
    
    //-- Box Cliente
    oPrint:box(nLin,nCol,nLin + 150,nCol + 550, "-6")
    oPrint:say(nLin + 30,nCol + 10,'Cliente',font(,,.T.,))
    
    cTexto := Substr(cIdCli,1,30)
    oPrint:say(nLin + 70,nCol + 10,cTexto,font(,,,))
    
    IF Len(AllTrim(cIdCli)) > 30
        cTexto := Substr(cIdCli,31,30)
        oPrint:say(nLin + 110,nCol + 10,cTexto,font(,,,))
    EndIF    

    nLin += 150; nLin += nAdd 

    //-- Box Item
    oPrint:box(nLin,nCol,nLin + 150,nCol + 550, "-6")
    oPrint:say(nLin + 30,nCol + 10,'Item',font(,,.T.,))
    
    cTexto := Substr(cItem,1,30)
    oPrint:say(nLin + 70,nCol + 10,cTexto,font(,,,))
    
    IF Len(AllTrim(cItem)) > 30
        cTexto := Substr(cItem,31,30)
        oPrint:say(nLin + 110,nCol + 10,cTexto,font(,,,))
    EndIF    

    nLin += 150; nLin += nAdd 

    //-- Box Tara
    oPrint:box(nLin,nCol,nLin + 150,nCol + 250, "-6")
    oPrint:say(nLin + 30,nCol + 10, 'Peso Tara', font(,,.T.,))
   
    cTexto := AllTrim(Transform(nTara,"@E 999,999.9999")) + ' TL'
    oPrint:say(nLin + 70,nCol + 10,cTexto,font(,,,))
 
    //-- Box Peso Bruto
    oPrint:box(nLin,nCol + 300,nLin + 150,nCol + 550, "-6")
    oPrint:say(nLin + 30,nCol + 310,'Peso Bruto',font(,,.T.,))
    
    cTexto := AllTrim(Transform(nPesoB,"@E 999,999.9999")) + ' TL'
    oPrint:say(nLin + 70,nCol + 310,cTexto,font(,,,))
    
    nLin += 150; nLin += nAdd

    //-- Box Volume
    oPrint:box(nLin,nCol,nLin + 150,nCol + 250, "-6")
    oPrint:say(nLin + 30,nCol + 10, 'Volume', font(,,.T.,))
   
    cTexto := AllTrim(Transform(nVol,"@E 999,999.999999")) + 'M3'
    oPrint:say(nLin + 70,nCol + 10,cTexto,font(,,,))
 
    //-- Box Peso Liquido
    oPrint:box(nLin,nCol + 300,nLin + 150,nCol + 550, "-6")
    oPrint:say(nLin + 30,nCol + 310,'Peso Liquido',font(,,.T.,))
    
    cTexto := AllTrim(Transform(nPesoL,"@E 999,999.9999")) + ' TL'
    oPrint:say(nLin + 70,nCol + 310,cTexto,font(,,,))

    nLin += 150; nLin += nAdd

    //-- Box Motorista
    oPrint:box(nLin,nCol,nLin + 150,nCol + 550, "-6")
    oPrint:say(nLin + 30,nCol + 10,'Motorista',font(,,.T.,))
    
    cTexto := Substr(cMotorista,1,30)
    oPrint:say(nLin + 70,nCol + 10,cTexto,font(,,,))
    
    IF Len(AllTrim(cMotorista)) > 30
        cTexto := Substr(cMotorista,31,30)
        oPrint:say(nLin + 110,nCol + 10,cTexto,font(,,,))
    EndIF    

    nLin += 150; nLin += nAdd; nLin += nAdd 

    //-- Area de Assinatura
    oPrint:say(nLin,nCol,'Assinatura', font(,,.T.,)); nLin += (nAdd * 2)
    oPrint:line(nLin,nCol,nLin,nCol + 550,,"-6"); nLin += (nAdd * 2)

    //-- Area de identificacao do operador do sistema
    oPrint:say(nLin,nCol,'Operador', font(,,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,FwGetUserName(RetCodUsr()), font(,,,))

    oPrint:endPage()
    oPrint:print()

Return
