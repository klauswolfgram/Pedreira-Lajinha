#include 'totvs.ch'

/*/{Protheus.doc} User Function APPG009
    Programa para importacao do cadastro de produtos e saldos iniciais.
    Utiliza com base o arquivos csv C:\Temp\produtos.csv
    @type  User Function
    @author Klaus Wolfgram
    @since 30/10/2020
    @version 1.0
    /*/
User Function APPG009

    Private cArquivo := 'C:\Temp\produtos.csv'
    Private oProcess

    IF .Not. File(cArquivo)
        Return MsgStop('Arquivo nao encontrado','Erro')
    EndIF    

    oProcess := MsNewProcess():New({|| fExecuta()},'Alterando arquivos','Aguarde...')

    IF .Not. MsgYesNo('Confirma a importacao do arquivo?')
        Return
    EndIF

    oProcess:activate()    
    
Return

Static Function fExecuta

    Local nHdl      := FT_FUSE(cArquivo)
    Local nLinhas
    Local cBuffer   := ''
    Local aDados[0]
    Local aProd[0]     
    Local x

    IF nHdl < 0
        Return MsgStop('Erro na leitura do arquivo','Erro')
    EndIF

    nLinhas := FT_FLASTREC()

    oProcess:setRegua1(nLinhas)

    FT_FGOTOP()
    x := 1

    While .Not. FT_FEOF()
        
        oProcess:incRegua1('Linha ' + cValToChar(x) + ' de ' + cValToChar(nLinhas))
        cBuffer := FT_FREADLN()

        IF x = 1
            x++
            FT_FSKIP()
            Loop
        EndIF 

        x++     

        IF x > nLinhas 
            Exit
        EndIF      

        While AT(';;',cBuffer) > 0
            cBuffer := StrTran(cBuffer,";;",";.;")
        Enddo

        IF Substr(cBuffer,Len(cBuffer),1) = ';'
            cBuffer += '.'
        EndIF    

        aDados := StrToKArr(cBuffer,';')

        cGrupo  := aDados[01]; cGrupo   := AllTrim(cGrupo)
        cCodigo := aDados[02]; cCodigo  := IIF(AllTrim(cCodigo) = '.','',cCodigo                      )
        cDescric:= aDados[03]; cDescric := Substr(FWNoAccent(cDescric),1,TamSX3('B1_DESC')[1]         )
        cTipo   := aDados[04]
        cUM     := aDados[05]; cUM      := IIF(AllTrim(cUM) = 'M','MT',cUM                            )      
        cLocPad := aDados[06]; cLocPad  := IIF(AllTrim(cLocPad)= '.','01' ,cLocPad                    )
        cUM2    := aDados[07]; cUM2     := IIF(AllTrim(cUM2  ) = '.',''   ,cUM2                       )
        nFator  := aDados[08]; nFator   := IIF(AllTrim(nFator) = '.',0    ,Val(StrTran(nFator,',','.')))
        cTipoFat:= aDados[09]; cTipoFat := IIF(AllTrim(cTipoFat) = '.','',Upper(Substr(cTipoFat,1,1  )))
        nPreco  := aDados[10]; nPreco   := IIF(AllTrim(nPreco) = '.',0    ,Val(StrTran(nPreco,',','.')))
        nPonto  := aDados[11]; nPonto   := IIF(AllTrim(nPonto) = '.',0    ,Val(StrTran(nPonto,',','.')))
        nLote   := aDados[12]; nLote    := IIF(AllTrim(nLote ) = '.',0    ,Val(StrTran(nLote ,',','.')))
        nLoteM  := aDados[13]; nLoteM   := IIF(AllTrim(nLoteM) = '.',0    ,Val(StrTran(nLoteM,',','.')))
        nSaldo  := aDados[14]; nSaldo   := IIF(AllTrim(nSaldo) = '.',0    ,Val(StrTran(nSaldo,',','.')))

        cUM2    := IIF(AllTrim(cUM2) = 'M','MT',cUM2)     

        cTipoFat:= IIF(Empty(cTipoFat),'M',cTipoFat)   

        aDados  := {{"B1_GRUPO"     ,cGrupo  ,Nil},;
                    {"B1_COD"       ,cCodigo ,Nil},;
                    {"B1_DESC"      ,cDescric,Nil},;
                    {"B1_TIPO"      ,cTipo   ,Nil},;
                    {"B1_UM"        ,cUM     ,Nil},;
                    {"B1_LOCPAD"    ,cLocPad ,Nil},;
                    {"B1_POSIPI"    ,""      ,NIL},;
                    {"B1_ORIGEM"    ,"0"     ,NIL},;
                    {"B1_SEGUM"     ,cUM2    ,NIL},;
                    {"B1_CONV"      ,nFator  ,NIL},;
                    {"B1_TIPCONV"   ,cTipoFat,NIL},;
                    {"B1_PRV1"      ,nPreco  ,NIL},;
                    {"B1_EMIN"      ,nPonto  ,NIL},;
                    {"B1_LE"        ,nLote   ,NIL},;
                    {"B1_LM"        ,nLoteM  ,NIL}}
//                  {"B1_SALDO"     ,nSaldo  ,NIL}}

        aadd(aProd,aDados)            

        FT_FSKIP()

    Enddo    

    FT_FUSE()

    oProcess:setRegua2(Len(aProd))

    For x := 1 To Len(aProd)

        oProcess:incRegua2('Incluindo produto ' + cValToChar(x) + ' de ' + cValToChar(Len(aProd)))

        lMsErroAuto := .F.
        
        aDados      := aClone(aProd[x])
        
        cGrupo      := AllTrim(aDados[1,2])
        cProduto    := aDados[2,2]

        IF Empty(cProduto)

            IF SBM->(dbSetOrder(1),dbSeek(xFilial('SBM')+cGrupo))
                
                y := 1

                cCodigo := StrZero(y,4)

                While SB1->(dbSetOrder(1),dbSeek(xFilial('SB1')+cGrupo+cCodigo))
                    y++
                    cCodigo := StrZero(y,4)
                Enddo   

                SBM->(reclock('SBM',.F.),BM_YSEQSB1 := cCodigo,msunlock()) 
                
                /*/
                IF Empty(cCodigo)
                    cCodigo := '0001'
                    SBM->(reclock('SBM',.F.),BM_YSEQSB1 := cCodigo,msunlock())
                Else
                    cCodigo := StrZero(Val(cCodigo) + 1,4)
                    SBM->(reclock('SBM',.F.),BM_YSEQSB1 := cCodigo,msunlock())
                EndIF
                /*/   

                cProduto := cGrupo + cCodigo

            EndIF

        EndIF   

        aDados[2,2] := cProduto     

        IF SB1->(dbSetOrder(1),dbSeek(xFilial('SB1')+cProduto)) 
            MATA010(aDados,4)
        Else
            MATA010(aDados,3)
        EndIF    

        IF lMsErroAuto

            MsgStop(MostraErro(),'Erro')

            IF MsgYesNo('Cancelar importacao')
                Return
            EndIF

        EndIF

    Next 

    MsgInfo('Fim da importacao')

Return
