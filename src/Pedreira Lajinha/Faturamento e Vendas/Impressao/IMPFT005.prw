#include 'totvs.ch'

/*/{Protheus.doc} IMPFT005
    Funcao auxiliar para impressao do pedido de vendas por impressora termica. Mod 2
    @type  User Function
    @author Klaus Wolfgram
    @since 30/07/2022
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

User Function IMPFT005()

    Local cDescPrd      := ''

    Local cPlaca      := ''//'AAA-9999'
    Local cIdCli      := ''//'NOME DO CLIENTE'
    Local cItem       := ''
    Local nTara       := 0//9999.99
    Local nPesoB      := 0//19999.99
    Local nPesoL      := 0//10000.00
    Local nVol        := 0.00
    Local cMotorista  := ''//'NOME DO MOTORISTA'  
    Local cDataHora   := ''          
    
    SA1->(dbSetOrder(1),dbSeek(xFilial(alias())+(cArqSZ3)->(Z3_CLIENTE+Z3_LOJA)))
    DA3->(dbSetOrder(1),dbSeek(xFilial(alias())+(cArqSZ3)->Z3_VEICULO))
    DA4->(dbSetOrder(1),dbSeek(xFilial(alias())+DA3->DA3_MOTORI))

    /*/IF conpad1(,,,'SZ4')
        cItem           := SZ4->Z4_ITEM
    EndIF/*/

    cItem := fnGetSZ4()

    IF empty(cItem)
        
        SZ4->(dbSetOrder(1),dbSeek((cArqSZ3)->(Z3_FILIAL+Z3_CODIGO)))

        While .not. SZ4->(eof()) .and. SZ4->(Z4_FILIAL+Z4_CODIGO) == (cArqSZ3)->(Z3_FILIAL+Z3_CODIGO)

            cDataHora   := alltrim(SZ4->Z4_DTHRPES)

            IF SZ4->Z4_TIPO == '1'
                nTara   := round(iif(alltrim(SZ4->Z4_UM) == 'KG',SZ4->Z4_PESO / 1000,SZ4->Z4_PESO),3)
                nPesoB  += nTara
                SZ4->(dbSkip())
                Loop
            Else
                nPesoL  += round(iif(alltrim(SZ4->Z4_UM) == 'KG',SZ4->Z4_PESO / 1000,SZ4->Z4_PESO),3)
                nPesoB  += round(iif(alltrim(SZ4->Z4_UM) == 'KG',SZ4->Z4_PESO / 1000,SZ4->Z4_PESO),3)
            EndIF 

            SB1->(dbSetOrder(1),dbSeek(xFilial(alias())+SZ4->Z4_PRODUTO))
            
            cDescPrd    := alltrim(SB1->B1_DESC)    
            nVol        := round(iif(SB1->B1_YVOLUME > 0,nPesoL * SB1->B1_YVOLUME,1),3)   

            SZ4->(dbSkip())

        Enddo

    Else

        SZ4->(dbSetOrder(1),dbSeek((cArqSZ3)->(Z3_FILIAL+Z3_CODIGO)+cItem))

        IF SZ4->Z4_TIPO == '1'
            
            cDescPrd    := ''
            nTara       := round(iif(alltrim(SZ4->Z4_UM) == 'KG',SZ4->Z4_PESO / 1000,SZ4->Z4_PESO),3)
            nPesoB      := 0
            nPesoL      := 0
            nVol        := 0

            cDataHora   := alltrim(SZ4->Z4_DTHRPES)

        Else

            SB1->(dbSetOrder(1),dbSeek(xFilial(alias())+SZ4->Z4_PRODUTO))
            cDescPrd    := alltrim(SB1->B1_DESC)

            nPesoL      := round(iif(alltrim(SZ4->Z4_UM) == 'KG',SZ4->Z4_PESO / 1000,SZ4->Z4_PESO),3)
            nVol        := round(iif(SB1->B1_YVOLUME > 0,nPesoL * SB1->B1_YVOLUME,1),3) 

            SZ4->(dbSetOrder(1),dbSeek((cArqSZ3)->(Z3_FILIAL+Z3_CODIGO)))

            nTara       := 0

            While .not. SZ4->(eof()) .and. SZ4->(Z4_FILIAL+Z4_CODIGO) == (cArqSZ3)->(Z3_FILIAL+Z3_CODIGO)

                IF SZ4->Z4_ITEM == cItem
                    exit
                EndIF

                nTara  += round(iif(alltrim(SZ4->Z4_UM) == 'KG',SZ4->Z4_PESO / 1000,SZ4->Z4_PESO),3)    
                cDataHora := alltrim(SZ4->Z4_DTHRPES)

                SZ4->(dbSkip())
            
            Enddo

            nPesoB := nTara + nPesoL

        EndIF    

    EndIF    

    cPlaca              := transform(alltrim(DA3->DA3_PLACA),"@R ###-####")
    cIdCli              := alltrim(SA1->A1_NOME)

    cMotorista          := alltrim(DA4->DA4_NOME)

    IF empty(cDataHora)
        cDataHora := alltrim(iif(empty((cArqSZ3)->Z3_DTHRPES), dtoc((cArqSZ3)->Z3_DATA) + ' ' + substr(time(),1,5),(cArqSZ3)->Z3_DTHRPES))
    EndIF    

    imprimir(cPlaca,cIdCli,cDescPrd,nTara,nPesoB,nPesoL,nVol,cMotorista,cDataHora)    
    
Return 

Static Function font(cFont,nTam,lNegrito,lItalico)

    Local oFont     := Nil

    Default cFont   := 'Arial'
    Default nTam    := 10
    Default lNegrito:= .F.
    Default lItalico:= .F.

    oFont           := TFont():New(cFont,,nTam,,lNegrito,,,,.T.,lItalico)

Return oFont

Static Function Imprimir(cPlaca,cIdCli,cItem,nTara,nPesoB,nPesoL,nVol,cMotorista,cDataHora)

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

    oPrint:say(nLin,nCol,'CNPJ: '   + transform(SM0->M0_CGC,"@R 99.999.999/9999-99") + '  Ticket: # ' + (cArqSZ3)->Z3_CODIGO, font(,,.T.,)); nLin += nAdd
//--oPrint:say(nLin,nCol,'Ticket: ' + (cArqSZ3)->Z3_CODIGO, font(,,.T.,)); nLin += nAdd
    oPrint:box(nLin,nCol,nLin + 150,nCol + 550, "-6") //Box Placa
    oPrint:say(nLin + 30,nCol + 10,'Placa',font(,,.T.,))
    oPrint:say(nLin + 70,nCol + 10,cPlaca ,font(,,,)); nLin += 150; nLin += nAdd 
    
    //-- Box Cliente
    oPrint:box(nLin,nCol,nLin + 150,nCol + 550, "-6")
    oPrint:say(nLin + 30,nCol + 10,'Cliente',font(,,.T.,))
    
    cTexto := Substr(cIdCli,1,30)
    oPrint:say(nLin + 70,nCol + 10,cTexto,font(,,,))
    
    IF Len(alltrim(cIdCli)) > 30
        cTexto := Substr(cIdCli,31,30)
        oPrint:say(nLin + 110,nCol + 10,cTexto,font(,,,))
    EndIF    

    nLin += 150; nLin += nAdd 

    //-- Box Item
    oPrint:box(nLin,nCol,nLin + 150,nCol + 550, "-6")
    oPrint:say(nLin + 30,nCol + 10,'Item',font(,,.T.,))
    
    cTexto := Substr(cItem,1,30)
    oPrint:say(nLin + 70,nCol + 10,cTexto,font(,,,))
    
    IF Len(alltrim(cItem)) > 30
        cTexto := Substr(cItem,31,30)
        oPrint:say(nLin + 110,nCol + 10,cTexto,font(,,,))
    EndIF    

    nLin += 150; nLin += nAdd 

    //-- Box Tara
    oPrint:box(nLin,nCol,nLin + 150,nCol + 250, "-6")
    oPrint:say(nLin + 30,nCol + 10, 'Peso Tara', font(,,.T.,))
   
    cTexto := alltrim(transform(nTara,"@E 999,999.9999")) + ' TL'
    oPrint:say(nLin + 70,nCol + 10,cTexto,font(,,,))
 
    //-- Box Peso Bruto
    oPrint:box(nLin,nCol + 300,nLin + 150,nCol + 550, "-6")
    oPrint:say(nLin + 30,nCol + 310,'Peso Bruto',font(,,.T.,))
    
    cTexto := alltrim(transform(nPesoB,"@E 999,999.9999")) + ' TL'
    oPrint:say(nLin + 70,nCol + 310,cTexto,font(,,,))
    
    nLin += 150; nLin += nAdd

    //-- Box Volume
    oPrint:box(nLin,nCol,nLin + 150,nCol + 250, "-6")
    oPrint:say(nLin + 30,nCol + 10, 'Volume Estimado', font(,,.T.,))
   
    cTexto := alltrim(transform(nVol,"@E 999,999,999.99")) + ' M3'
    oPrint:say(nLin + 70,nCol + 10,cTexto,font(,,,))
 
    //-- Box Peso Liquido
    oPrint:box(nLin,nCol + 300,nLin + 150,nCol + 550, "-6")
    oPrint:say(nLin + 30,nCol + 310,'Peso Liquido',font(,,.T.,))
    
    cTexto := alltrim(transform(nPesoL,"@E 999,999.9999")) + ' TL'
    oPrint:say(nLin + 70,nCol + 310,cTexto,font(,,,))

    nLin += 150; nLin += nAdd

    //-- Box Motorista
    oPrint:box(nLin,nCol,nLin + 150,nCol + 550, "-6")
    oPrint:say(nLin + 30,nCol + 10,'Motorista',font(,,.T.,))
    
    cTexto := Substr(cMotorista,1,30)
    oPrint:say(nLin + 70,nCol + 10,cTexto,font(,,,))
    
    IF Len(alltrim(cMotorista)) > 30
        cTexto := Substr(cMotorista,31,30)
        oPrint:say(nLin + 110,nCol + 10,cTexto,font(,,,))
    EndIF    

    nLin += 150; nLin += nAdd//; nLin += nAdd 

    oPrint:box(nLin,nCol,nLin + 75,nCol + 550, "-6")
    cTexto := cDataHora 
    oPrint:say(nLin + 30, nCol + 10,cTexto,font(,,.T.,))
    nLin += 075; nLin += nAdd; nLin += nAdd

    //-- Area de Assinatura
    oPrint:say(nLin,nCol,'Assinatura', font(,,.T.,)); nLin += (nAdd * 2)
    oPrint:line(nLin,nCol,nLin,nCol + 550,,"-6"); nLin += (nAdd * 2)

    //-- Area de identificacao do operador do sistema
    oPrint:say(nLin,nCol,'Operador', font(,,.T.,)); nLin += nAdd
    oPrint:say(nLin,nCol,fwGetUserName(retCodUsr()), font(,,,)); nLin += (nAdd * 2)
    oPrint:say(nLin,nCol,'O VOLUME ESTIMADO NAO VALE'); nLin += nAdd
    oPrint:say(nLin,nCol,'COMO AFERICAO DE CARGA')

    oPrint:endPage()
    oPrint:print()

Return

/*/{Protheus.doc} fnGetSZ4
    Mostra tela para selecao de item
    @type  Static Function
    @author Klaus Wolfgram
    @since 27/01/2023
    @version 1.0
    /*/
Static Function fnGetSZ4()

    Local cAliasSQL     := getNextAlias()
    Local oDlg,oGet     := nil
    Local lClick        := .F.
    Local nStyle        := GD_UPDATE
    Local aHeader       := array(0)
    Local aCols         := array(0)

    Private cItemZ4     := ''

    BeginSQL alias cAliasSQL
        SELECT * FROM %table:SZ4% SZ4
        WHERE SZ4.%notdel%
        AND Z4_FILIAL+Z4_CODIGO = %exp:(cArqSZ3)->(Z3_FILIAL+Z3_CODIGO)%
        ORDER BY Z4_ITEM
    EndSQL

    aadd(aHeader,{'Item'    ,'Z4_ITEM'   ,'@!'                  ,03,0,'',.T.,'C','',''})
    aadd(aHeader,{'Produto' ,'Z4_DESCRIC','@!'                  ,40,0,'',.T.,'C','',''})
    aadd(aHeader,{'Peso'    ,'Z4_PESO'   ,'@E 999,999,999.9999' ,14,4,'',.T.,'N','',''})
    aadd(aHeader,{'Total'   ,'Z4_PESO'   ,'@E 999,999,999.99'   ,12,2,'',.T.,'N','',''})

    While .not. (cAliasSQL)->(eof())
        (cAliasSQL)->(aadd(aCols,{Z4_ITEM, posicione('SB1',1,xFilial('SB1')+Z4_PRODUTO,'B1_DESC'),Z4_PESO,Z4_TOTAL,.F.}))
        (cAliasSQL)->(dbSkip())
    Enddo

    IF empty(aCols)
        aadd(aCols,{'001','',0,0,.F.})
    EndIF

    (cAliasSQL)->(dbCloseArea())

    oDlg            := tDialog():new(0,0,200,1000,"Item de Pesagem",,,,,CLR_BLACK,CLR_WHITE,,,.T.)
    oGet            := msNewGetDados():New(010,010,090,490,nStyle,"allWaysTrue()","allWaysTrue()","+Z4_ITEM",Nil,0,999,"allWaysFalse()",Nil,"allWaysFalse()",oDlg,aHeader,aCols,,) 

    oGet:setEditLine(.F.)
    oGet:oBrowse:bldblclick := {|| cItemZ4 := gdFieldGet('Z4_ITEM',oGet:nAT,,oGet:aHeader,oGet:aCols), lClick := .T., oDlg:end()}                 

    oDlg:lCentered  := .T. 
    oDlg:activate()

    SZ4->(dbSetOrder(1),dbSeek((cArqSZ3)->(Z3_FILIAL+Z3_CODIGO)+cItemZ4))
    
Return cItemZ4
