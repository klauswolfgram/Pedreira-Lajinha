#include 'totvs.ch'

/*/{Protheus.doc} User Function APPG012
    Programa para importacao de dados de contas a receber e pagar
    @type  User Function
    @author Klaus Wolfgram
    @since 31/12/2020
    @version 1.0
    @param cOpcao, Character, Indica o tipo de importação, R = Receber, P = Pagar
    /*/
User Function APPG012(cOpcao)

    Private oProcess := Nil

    Default cOpcao := 'P'

    IF cOpcao == 'R'
        oProcess := msnewprocess():new({|| impse1()},'Importação de dados','Aguarde...',.T.)
    else
        oProcess := msnewprocess():new({|| impse2()},'Importação de dados','Aguarde...',.T.)
    EndIF    

    oProcess:activate()    
    
Return

//-- Importa contas a receber
Static Function impse1()

    Local cArquivo  := 'C:\Temp\titulos_receber.csv'
    Local cArqLog   := '\data\log_imp_contas_a_receber_' + strtran(time(),':','-') + '.log'
    Local cAuxLog   := ''
    Local nHdl      := FT_FUSE(cArquivo)
    Local nHdlLog   := FCreate(cArqLog)
    Local aDados    := {}
    Local aAux      := {}
    Local x

    Private lMsErroAuto := .F.

    IF nHdl <= 0
        MsgStop('Erro na leitura do arquivo')
        Return
    EndIF    

    oprocess:setregua1(FT_FLASTREC())

    FT_FGOTOP()

    x := 0

    While .Not. FT_FEOF()
    
        x++
        oprocess:incregua1('Linha ' + cvaltochar(x))
        aadd(aAux,StrToKArr2(FT_FREADLN(),';',.T.))

        FT_FSKIP()

    Enddo

    x := 0

    FT_FUSE()

    oprocess:setregua2(Len(aAux))

    For x := 1 To Len(aAux)

        IF x = 1
            Loop
        EndIF 

        cCodigo := aaux[x,1]
        cNomeCli:= aaux[x,2]
        
        IF Empty(cCodigo)
            FWrite(nHdlLog,CRLF + 'LINHA ' + cValToChar(x) + ' - DADOS NAO INFORMADOS')
            Loop
        EndIF

        ccgc    := AllTrim(strtran(strtran(strtran(aaux[x,3],'.',''),'-'),'/',''))
        cTipo   := AllTrim(aaux[x,4])
        cTipo   := IIF(cTipo == 'NCF','NCC',cTipo)
        cNumero := substr(aaux[x,5],1,8)
        nSaldo  := strtran(aaux[x,6],'.','')
        nSaldo  := val(strtran(nSaldo,',','.'))
        demissao:= ctod(aaux[x,7])
        dvencto := datavalida(ctod(aaux[x,8]),.T.)
        chist   := AllTrim(aaux[x,9])
        cFilTit := AllTrim(aaux[x,11])
        cNaturez:= '101'  

        oProcess:incregua2('LINHA ' + cvaltochar(x) + ' - ' + cNumero)

        IF .Not. SA1->(dbSetOrder(3),dbseek(xFilial('SA1')+ccgc))
            IF .Not. SA1->(dbSetOrder(1),dbseek(xFilial('SA1')+cCodigo))
                FWrite(nHdlLog,CRLF + 'LINHA ' + cValToChar(x) + ' - CLIENTE NAO ENCONTRADO')
                Loop
            EndIF
        EndIF
        
        aDados  := {}
        
        aadd(aDados,{"E1_FILIAL"    ,cFilTit        ,Nil})
        aadd(aDados,{"E1_PREFIXO"   ,'IMP'          ,Nil})
        aadd(aDados,{"E1_NUM"       ,cNumero        ,Nil})
        aadd(aDados,{"E1_PARCELA"   ,''             ,Nil})
        aadd(aDados,{"E1_TIPO"      ,cTipo          ,Nil})
        aadd(aDados,{"E1_NATUREZ"   ,cNaturez       ,Nil})
        aadd(aDados,{"E1_CLIENTE"   ,SA1->A1_COD    ,Nil})
        aadd(aDados,{"E1_LOJA"      ,SA1->A1_LOJA   ,Nil})
        aadd(aDados,{"E1_NOMCLI"    ,cNomeCli       ,Nil})
        aadd(aDados,{"E1_EMISSAO"   ,demissao       ,Nil})
        aadd(aDados,{"E1_VENCTO"    ,dvencto        ,Nil})
        aadd(aDados,{"E1_VENCREA"   ,dvencto        ,Nil})
        aadd(aDados,{"E1_VALOR"     ,nSaldo         ,Nil})
        aadd(aDados,{"E1_HIST"      ,chist          ,Nil})
        aadd(aDados,{"E1_MOEDA"     ,1              ,Nil})

        cFilAnt := cFilTit
        cModulo := 'FIN'
        nModulo := 6

        lMsErroAuto := .F.

        fina040(aDados,3)

        IF lMsErroAuto

            cAuxLog := 'log_inclusao_contas_a_receber_linha_' + cValToChar(x) + '_' + strtran(time(),':','-') + '.log'
            MostraErro('\data\',cAuxLog)

            FWrite(nHdlLog,CRLF + 'LINHA ' + cValToChar(x) + ' - ERRO NA INCLUSAO DO TITULO ' + cAuxLog)

        Else

            FWrite(nHdlLog,CRLF + 'LINHA ' + cValToChar(x) + ' - TITULO OK')

        EndIF    

    Next       

    FClose(nHdlLog)   

    MsgInfo('Fim do processamento')

Return

//-- Importa contas a pagar
Static Function impse2()

    Local cArquivo  := 'C:\Temp\titulos_pagar.csv'
    Local cArqLog   := '\data\log_imp_contas_a_pagar_' + strtran(time(),':','-') + '.log'
    Local cAuxLog   := ''
    Local nHdl      := FT_FUSE(cArquivo)
    Local nHdlLog   := FCreate(cArqLog)
    Local aDados    := {}
    Local aAux      := {}
    Local x

    Private lMsErroAuto := .F.

    IF nHdl <= 0
        MsgStop('Erro na leitura do arquivo')
        Return
    EndIF    

    oprocess:setregua1(FT_FLASTREC())

    FT_FGOTOP()

    x := 0

    While .Not. FT_FEOF()
    
        x++
        oprocess:incregua1('Linha ' + cvaltochar(x))
        aadd(aAux,StrToKArr2(FT_FREADLN(),';',.T.))

        FT_FSKIP()

    Enddo

    x := 0

    FT_FUSE()

    oprocess:setregua2(Len(aAux))

    For x := 1 To Len(aAux)

        IF x = 1
            Loop
        EndIF 

        cCodigo := AllTrim(aaux[x,1])
        cLoja   := AllTrim(aaux[x,2])
        
        IF Empty(cCodigo)
            FWrite(nHdlLog,CRLF + 'LINHA ' + cValToChar(x) + ' - DADOS NAO INFORMADOS')
            Loop
        EndIF

        cNomeFor:= AllTrim(aaux[x,3])
        cTipo   := AllTrim(aaux[x,4])
        cTipo   := IIF(cTipo == 'NCC','NDF',cTipo)
        cNumero := aaux[x,5]
        nSaldo  := strtran(aaux[x,6],'.','')
        nsaldo  := val(strtran(nSaldo,',','.'))
        demissao:= ctod(aaux[x,7])
        dvencto := datavalida(ctod(aaux[x,8]),.T.)
        ccusto   := AllTrim(aaux[x,9])
        cNaturez := AllTrim(aaux[x,10])
        cNaturez := IIF(cNaturez,'202202','202002')
        cFilTit := AllTrim(aaux[x,11])  
        chist   := 'IMPORTACAO CONTAS A PAGAR'

        IF AT('/',cNumero) > 0
            cParcela := substr(cNumero,AT('/',cNumero) + 1)
            cNumero  := substr(cNumero,1,AT('/',cNumero) - 1)
        Else
            cParcela := ''    
        EndIF

        oProcess:incregua2('LINHA ' + cvaltochar(x) + ' - ' + cNumero)

        IF .Not. SA2->(dbSetOrder(1),dbseek(xFilial('SA1')+cCodigo+cLoja))
            FWrite(nHdlLog,CRLF + 'LINHA ' + cValToChar(x) + ' - FORNECEDOR NAO ENCONTRADO')
            Loop
        EndIF
        
        aDados  := {}
        
        aadd(aDados,{"E2_FILIAL"    ,cFilTit        ,Nil})
        aadd(aDados,{"E2_PREFIXO"   ,'IMP'          ,Nil})
        aadd(aDados,{"E2_NUM"       ,cNumero        ,Nil})
        aadd(aDados,{"E2_PARCELA"   ,cParcela       ,Nil})
        aadd(aDados,{"E2_TIPO"      ,cTipo          ,Nil})
        aadd(aDados,{"E2_NATUREZ"   ,cNaturez       ,Nil})
        aadd(aDados,{"E2_FORNECE"   ,SA2->A2_COD    ,Nil})
        aadd(aDados,{"E2_LOJA"      ,SA2->A2_LOJA   ,Nil})
        aadd(aDados,{"E2_NOMFOR"    ,SA2->A2_NOME   ,Nil})
        aadd(aDados,{"E2_EMISSAO"   ,demissao       ,Nil})
        aadd(aDados,{"E2_VENCTO"    ,dvencto        ,Nil})
        aadd(aDados,{"E2_VENCREA"   ,dvencto        ,Nil})
        aadd(aDados,{"E2_VALOR"     ,nSaldo         ,Nil})
        aadd(aDados,{"E2_HIST"      ,chist          ,Nil})
        aadd(aDados,{"E2_MOEDA"     ,1              ,Nil})
        aadd(aDados,{"E2_CCUSTO"    ,ccusto         ,Nil})

        cFilAnt := cFilTit
        cModulo := 'FIN'
        nModulo := 6

        lMsErroAuto := .F.

        fina050(aDados,3)

        IF lMsErroAuto

            cAuxLog := 'log_inclusao_contas_a_pagar_linha_' + cValToChar(x) + '_' + strtran(time(),':','-') + '.log'
            MostraErro('\data\',cAuxLog)

            FWrite(nHdlLog,CRLF + 'LINHA ' + cValToChar(x) + ' - ERRO NA INCLUSAO DO TITULO ' + cAuxLog)

        Else

            FWrite(nHdlLog,CRLF + 'LINHA ' + cValToChar(x) + ' - TITULO OK')

        EndIF    

    Next       

    FClose(nHdlLog)   

    MsgInfo('Fim do processamento')

Return
