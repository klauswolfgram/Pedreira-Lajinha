#include 'totvs.ch'

/*/{Protheus.doc} User Function IMPFIN01
    Impressoa de titulos baixados por compensacao
    @type  User Function
    @author user
    @since 26/02/2021
    /*/
    
User Function IMPFIN01
    freport()
Return

Static Function freport

    Private oPrint  := TMSPrinter():New(OemToAnsi("Impressão de Orçamento"))

    IF .Not. oPrint:setup()
        Return
    EndIF

    oPrint:setportrait()    

    msaguarde({|| fimprimir()},'Gerando...','Aguarde...')

Return

Static Function fimprimir

    Local oFontP  := TFont():New("Courier New",12,12,,.F.,,,,.F.,.F.)
	Local oFontPN := TFont():New("Courier New",12,12,,.T.,,,,.F.,.F.)
	Local oFontMN := TFont():New("Courier New",16,16,,.T.,,,,.F.,.F.)
	Local oFontGN := TFont():New("Courier New",20,20,,.T.,,,,.F.,.F.)
    Local cArqBmp := '\system\lglr' + cEmpAnt + cFilAnt + '.bmp'
    Local cArqLogo:= 'C:\Temp\lglr' + cEmpAnt + cFilAnt + '.bmp'
    Local aArrFil := FwArrFilAtu()
    Local cNomeEmp:= IIF(Empty(OemToAnsi(aArrFil[17])),'Pedreira Lajinha',OemToAnsi(aArrFil[17]))

    Private nLinha := 10
    Private nTamLi := 45
    Private nLimite:= 2900
    Private nColMax:= 2300

    //-- Inicia a pagina de impressao
    oPrint:startpage()

    //-- Imprime o cabecalho
    oPrint:box(0100,0100,500,nColMax)

    //-- Logomarca
    CpyS2T(cArqBmp,'C:\Temp\')
    oPrint:saybitmap(0110,0110,cArqLogo,200,200)

    cValor := AllTrim(Transform(SE1->E1_VALOR,"@E 999,999,999.99"))
    cSaldo := AllTrim(Transform(SE1->E1_SALDO,"@E 999,999,999.99"))
    cAdt   := AllTrim(SE1->E1_PREFIXO) + '/' + AllTrim(SE1->E1_NUM) + '/' + AllTrim(SE1->E1_PARCELA) + '/' + AllTrim(SE1->E1_TIPO)
 
    oPrint:say(0140,0400,cNomeEmp                                                 ,oFontGN)
    oPrint:say(0210,0400,OemToAnsi('Adiantamento...: '  + cAdt                 )  ,ofontMN)
    oPrint:say(0260,0400,OemToAnsi('Emissao........: '  + DTOC(SE1->E1_EMISSAO))  ,oFontMN)
    oPrint:say(0310,0400,OemToAnsi('Vencimento.....: '  + DTOC(SE1->E1_VENCREA))  ,oFontMN)
    oPrint:say(0360,0400,OemToAnsi('Valor..........: '  + cValor               )  ,oFontMN)
    oPrint:say(0410,0400,OemToAnsi('Saldo..........: '  + cSaldo               )  ,oFontMN)

    oPrint:line(0550,0100,0550,nColMax); nLinha := 600
    SA1->(dbSetOrder(1),dbSeek(xFilial('SA1')+SE1->(E1_CLIENTE+E1_LOJA)))

    cCNPJ       := Transform(SA1->A1_CGC,"@R 99.999.999/9999-99")
    cEmail      := SA1->A1_EMAIL
    cTelefone   := AllTrim(SA1->A1_DDD) + StrTran(StrTran(AllTrim(SA1->A1_TEL),'-',''),' ','')
    cTelefone   := Transform(cTelefone,"@R (99) 9999-9999")

    oPrint:say(nLinha,0100,SA1->A1_NOME                   ,oFontPN); nLinha += nTamLi
    oPrint:say(nLinha,0100,'Telefone....: ' + cTelefone   ,oFontPN); nLinha += nTamLi
    oPrint:say(nLinha,0100,'Email.......: ' + cEmail      ,oFontPN); nLinha += nTamLi
    oPrint:say(nLinha,0100,'CNPJ........: ' + cCNPJ       ,ofontPN); nLinha += nTamLi

    nLinha += nTamLi

    oPrint:line(nLinha,0100,nLinha,nColMax); nLinha += nTamLi  

    oPrint:say(nLinha,0100,OemToAnsi('COMPENSAÇÕES'),oFontGN); nLinha += (nTamLi * 2)

    oPrint:say(nLinha,0100,OemToAnsi('TITULO '),oFontPN)
    oPrint:say(nLinha,0500,OemToAnsi('CLIENTE'),oFontPN)
    oPrint:say(nLinha,1200,OemToAnsi('VALOR'  ),oFontPN)
    oPrint:say(nLinha,1700,OemToAnsi('DATA'   ),oFontPN)
    oPrint:say(nLinha,2000,OemToAnsi('TIPO'   ),oFontPN)

    nLinha += nTamLi

    cAliasSQL := getNextAlias()

    cLike := "%" + "E5_DOCUMEN LIKE '" + SE1->(E1_PREFIXO+E1_NUM+E1_PARCELA+E1_TIPO) + "%'" + "%"

    BeginSQL Alias cAliasSQL

        COLUMN E5_DATA AS DATE

        SELECT * FROM %Table:SE5% SE5
        WHERE SE5.%notdel%
        AND E5_FILIAL = %Exp:xFilial('SE5',SE1->E1_FILIAL)%
        AND ((((E5_TIPODOC IN ('CP') AND E5_RECPAG = 'R') OR (E5_TIPODOC IN ('ES') AND E5_RECPAG = 'P')) AND E5_TIPO NOT IN ('NCC','RA') AND E5_MOTBX = 'CMP'
        AND %Exp:cLike%) OR (E5_PREFIXO = %exp:SE1->E1_PREFIXO% AND E5_NUMERO = %exp:SE1->E1_NUM% AND E5_TIPO = %exp:SE1->E1_TIPO% AND E5_PARCELA = %exp:SE1->E1_PARCELA% AND E5_MOTBX = 'CEC'))
        ORDER BY E5_DATA

    EndSQL

    nVlrTotal       := 0

    While .not. (cAliasSQL)->(eof())

        cTitulo     := (cAliasSQL)->(AllTrim(E5_PREFIXO) +'/'+ AllTrim(E5_NUMERO) + '/' + AllTrim(E5_TIPO))

        IF .not. empty((cAliasSQL)->E5_PARCELA)
            cTitulo += '/' + AllTrim(E5_PARCELA)
        EndIF

        cCliente    := posicione('SA1',1,xFilial('SA1')+(cAliasSQL)->(E5_CLIFOR+E5_LOJA),'A1_COD + "-" + A1_LOJA + "-" + A1_NREDUZ') 
        cValor      := AllTrim(Transform((cAliasSQL)->E5_VALOR,"@E 999,999,999.99"))
        cData       := DTOC((cAliasSQL)->E5_DATA)
        cTipo       := AllTrim((cAliasSQL)->E5_TIPODOC)

        IF (cAliasSQL)->E5_MOTBX == 'CEC'

            cSQL := "SELECT TOP 1 * FROM " + retSqlName('SE5') + " SE5 "
            cSQL += CRLF + "WHERE SE5.D_E_L_E_T_ = ' ' "
            cSQL += CRLF + "AND E5_IDENTEE = '" + (cAliasSQL)->E5_IDENTEE + "' "
            cSQL += CRLF + "AND E5_MOTBX = 'CEC' "
            cSQL += CRLF + "AND E5_RECPAG <> '" + (cAliasSQL)->E5_RECPAG + "' "

            cAliasAux := mpSysOpenQuery(cSQL)

            While .not. (cAliasAux)->(eof())

                cTitulo     := (cAliasAux)->(AllTrim(E5_PREFIXO) +'/'+ AllTrim(E5_NUMERO) + '/' + AllTrim(E5_TIPO))

                IF .not. empty((cAliasAux)->E5_PARCELA)
                    cTitulo += '/' + AllTrim(E5_PARCELA)
                EndIF

                cCliente    := posicione('SA1',1,xFilial('SA1')+(cAliasAux)->(E5_CLIFOR+E5_LOJA),'A1_COD + "-" + A1_LOJA + "-" + A1_NREDUZ') 
                cValor      := AllTrim(Transform((cAliasAux)->E5_VALOR,"@E 999,999,999.99"))
                cData       := DTOC(STOD((cAliasAux)->E5_DATA))
                cTipo       := AllTrim((cAliasAux)->E5_TIPODOC)            

                (cAliasAux)->(dbSkip())

            Enddo

            (cAliasAux)->(dbCloseArea())

        EndIF        

        IF cTIpo = 'ES'
            nVlrTotal -= (cAliasSQL)->E5_VALOR
        Else
            nVlrTotal += (cAliasSQL)->E5_VALOR            
        EndIF         

        oPrint:say(nLinha,0100,cTitulo          ,oFontP)
        oPrint:say(nLinha,0500,cCliente         ,oFontP)
        oPrint:say(nLinha,1200,cValor           ,oFontP)
        oPrint:say(nLinha,1700,cData            ,oFontP)
        oPrint:say(nLinha,2000,cTipo            ,oFontP)

        nLinha += nTamLi          

        IF nLinha > nLimite - 100
            oPrint:endpage()
            nLinha:= 100
            oPrint:startpage()
        EndIF

        (cAliasSQL)->(dbSkip())

    Enddo

    nLinha += nTamLi
    oPrint:line(nLinha,100,nLinha,nColMax)
    nLinha += nTamLi
    
    cVlr := AllTrim(transform(nVlrTotal ,"@E 999,999,999.99"))

    oPrint:say(nLinha,0100,'TOTAL...: ' + cVlr,oFontPN)

    oPrint:preview()

Return    
