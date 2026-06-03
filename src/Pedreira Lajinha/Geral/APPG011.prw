#include 'totvs.ch'

/*/{Protheus.doc} User Function APPG011
    Importacao do cadastro de produtos e saldos iniciais.
    @type  User Function
    @author Klaus Wolfgram
    @since 30/12/2020
    @version 1.0
    /*/

User Function APPG011

    Private oprocess := msnewprocess():new({|| importar()},'Importação de dados','Aguarde...',.T.)

    oprocess:activate()
    
Return

Static Function importar

    Local cArquivo  := 'C:\Temp\produtos_3.csv'
    Local cArqLog   := '\data\log_imp_produtos_' + strtran(time(),':','-') + '.log'
//  Local cAuxLog   := ''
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

        cGrupo := aaux[x,01]
        cCodigo:= getcodigo(cGrupo) 
        cDesc  := FWNoAccent(allTrim(aaux[x,03]))
        cDesc  := Substr(cDesc,1,TamSX3('B1_DESC')[1])
        cTipo  := allTrim(aaux[x,04])
        cTipo  := IIF(cTipo == 'UN','MC',cTipo)
        cUM    := allTrim(aaux[x,05])
        cUM    := IIF(cUM == 'M','MT',cUM)
        cLocPad:= allTrim(aaux[x,06])
        cLocPad:= IIF(Empty(cLocPad),'01',cLocPad)
        cSegUM := allTrim(aaux[x,07])
        cSegUM := IIF(AllTrim(cSegUM) $ 'BAG|RL','UN',cSegUM)
        xFator := aaux[x,08]
        xFator := IIF(Empty(xFator),0,val(strtran(xFator,',','.')))
        xTpConv:= allTrim(aaux[x,09])
        xTpConv:= IIF(Empty(xTpConv),'M',Upper(Substr(xTpConv,1,1)))
        xPreco := aaux[x,10]
        xPreco := IIF(Empty(xPreco),0,val(strtran(xPreco,',','.')))
        xPonto := aaux[x,11]
        xPonto := IIF(Empty(xPonto),0,val(strtran(xPonto,',','.')))
        xLoteE := aaux[x,12]
        xLoteE := IIF(Empty(xLoteE),0,val(strtran(xLoteE,',','.')))
        xLoteM := aaux[x,13]
        xLoteM := IIF(Empty(xLoteM),0,val(strtran(xLoteM,',','.')))
        xSaldo := aaux[x,14]
        xSaldo := IIF(Empty(xSaldo),0,val(strtran(xSaldo,',','.')))
        cNCM   := strtran(aaux[x,16],'.','')
        cNCM   := IIF(Empty(cNCM),'00000000',cNCM)
        xSolid := aaux[x,17]
        xSolid := IIF(Empty(xSolid),0,val(strtran(xSolid,',','.')))
        xFilAnt:= aaux[x,18]
        xFilAnt:= IIF(Empty(xFilAnt),'0101',xFilAnt)

        oprocess:incregua2(cDesc)

        IF Empty(cDesc)
            FWrite(nHdlLog,CRLF  + 'LINHA ' + cValToChar(x) + ' - LINHA SEM DESCRICAO')
            Loop
        EndIF    

        //-- Grava o pre cadastro do grupo, caso nao exista
        IF .Not. SBM->(dbSetOrder(1),dbSeek(xFilial('SBM')+cGrupo))
            SBM->(reclock('SBM',.T.),BM_FILIAL := xFilial('SBM'),BM_GRUPO := cGrupo,BM_DESC := cGrupo,msunlock())
        EndIF

        //-- Grava o pre cadastro do NCM, caso nao exista
        IF .Not. SYD->(dbSetOrder(1),dbSeek(xFilial('SYD')+cNCM))
            SYD->(reclock('SYD',.T.),YD_FILIAL := xFilial('SYD'),YD_TEC := cNCM,msunlock())
        EndIF

        aDados  := {}
        cFilAnt := xFilAnt
        
        aadd(aDados,{"B1_FILIAL" ,xFilial('SB1',xFilAnt) ,Nil})
    //  aadd(aDados,{"B1_COD"    ,cCodigo        ,Nil})
        aadd(aDados,{"B1_GRUPO"  ,cGrupo         ,Nil})
        aadd(aDados,{"B1_DESC"   ,cDesc          ,Nil})
        aadd(aDados,{"B1_TIPO"   ,cTipo          ,Nil})
        aadd(aDados,{"B1_POSIPI" ,cNCM           ,Nil})
        aadd(aDados,{"B1_LOCPAD" ,cLocPad        ,Nil})
        aadd(aDados,{"B1_UM"     ,cUM            ,Nil})
        aadd(aDados,{"B1_ORIGEM" ,'0'            ,Nil})
        aadd(aDados,{"B1_SEGUM"  ,cSegUM         ,Nil})
        aadd(aDados,{"B1_CONV"   ,xFator         ,Nil})
        aadd(aDados,{"B1_TIPCONV",xTpConv        ,Nil})
        aadd(aDados,{"B1_LE"     ,xLoteE         ,Nil})
        aadd(aDados,{"B1_LM"     ,xLoteM         ,Nil})
        aadd(aDados,{"B1_EMIN"   ,xPonto         ,Nil})
        aadd(aDados,{"B1_PICMENT",xSolid         ,Nil})

        lMsErroAuto := .F.

        //-- Inclui o produto
        Mata010(aDados,3)

        //-- Verifica se ocorreu erro durante o cadastro
        IF lMsErroAuto
            MostraErro('\data\','log_' + cGrupo + '_' + cCodigo + '_' + strtran(time(),":","-") + '.log')
            //cLog += CRLF + "LINHA: " + StrZero(x,4) + " - STATUS: ER - PRODUTO: " + cDesc
            FWrite(nHdlLog,CRLF + "LINHA: " + StrZero(x,4) + " - STATUS: ER - PRODUTO: " + cDesc)
        Else

            cCodigo := SB1->B1_COD

            //cLog += CRLF + "LINHA: " + StrZero(x,4) + " - STATUS: OK - PRODUTO: " + cCodigo + " - " + cDesc   
            FWrite(nHdlLog,CRLF +  "LINHA: " + StrZero(x,4) + " - STATUS: OK - PRODUTO: " + cCodigo + " - " + cDesc)

            IF SB1->(dbSetOrder(1),dbSeek(xFilial('SB1')+cCodigo))

                IF xSaldo > 0

                    aDados := {}
                    
                    aadd(aDados,{"B9_FILIAL",xFilial('SB9',xFilAnt),Nil})
                    aadd(aDados,{"B9_COD"   ,SB1->B1_COD   ,Nil})
                    aadd(aDados,{"B9_LOCAL" ,cLocPad       ,Nil})
                    aadd(aDados,{"B9_DATA"  ,ddatabase     ,Nil})
                    aadd(aDados,{"B9_QINI"  ,xSaldo        ,Nil})

                    IF xPreco > 0
                        aadd(aDados,{"B9_VINI1",xSaldo * xPreco,Nil})
                    EndIF

                    lMsErroAuto := .F.

                    MATA220(aDados,3)

                    IF lMsErroAuto
                        MostraErro('\data\','log_sb9_'+cCodigo+'_' + strtran(time(),":","-") + '.log')
                        //cLog += ' - ERRO NO LANCAMENTO DO SALDO SB9'
                        FWrite(nHdlLog, ' - ERRO NO LANCAMENTO DO SALDO SB9')
                    Else
                        //cLog += ' - SALDO SB9 OK'  
                        FWrite(nHdlLog, ' - SALDO SB9 OK')  
                    EndIF    

                EndIF

            Else

                //cLog += ' - ERRO PRODUTO NAO ENCONTRADO PARA SALDO INICIAL'
                FWrite(nHdlLog,' - ERRO PRODUTO NAO ENCONTRADO PARA SALDO INICIAL')     

            EndIF

        EndIF        

    Next

    MsgInfo('ok')
    FClose(nHdlLog)

Return

Static Function getcodigo(cGrupo)

    Local cCodigo   := ''
    Local cAliasSQL := getNextAlias()
    Local cWhere    := ''
    Local cSQL      := ''

    cWhere          := "B1_COD LIKE '" + cGrupo + "%' "
    cWhere          := "%" + cWhere + "%"

    BeginSQL Alias cAliasSQL
        SELECT IsNull(MAX(B1_COD),'0') B1_COD 
        FROM %Table:SB1% SB1
        WHERE SB1.%notdel%
        AND %Exp:cWhere%
    EndSQL

    cSQL := getLastQuery()[2]

    (cAliasSQL)->(dbEval({|| cCodigo := B1_COD}),dbCloseArea())

    cCodigo := cGrupo + strzero(val(AllTrim(strtran(cCodigo,cGrupo,''))) + 1,4) 

Return cCodigo
