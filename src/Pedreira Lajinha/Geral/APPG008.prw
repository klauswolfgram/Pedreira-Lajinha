#include 'totvs.ch'
#include 'fwmvcdef.ch'

/*/{Protheus.doc} User Function APPG008
    Cadastro de funcionários com controle de retirada de ferramentas, insumos e epi's.
    Padrão MVC.
    @type User Function
    @author Klaus Wolfgram
    @since 29/10/2020
    @version 1.0
    /*/
    
User Function APPG008

    Private cTabela := 'SZ0'
    Private cTabItm := 'SZ1'
    Private aRotina := menudef()
    Private oBrowse := FWMBrowse():New()

    oBrowse:setAlias(cTabela)
    oBrowse:setDescription("Cadastro de Funcionarios - Controle de ferramentas, insumos e epi's")
    oBrowse:setExecuteDef(4)
    oBrowse:setUseFilter(.T.)
    oBrowse:activate()
    
Return

Static Function menudef

    Local aRotina[0]

    ADD OPTION aRotina TITLE 'Pesquisar'    ACTION 'AxPesqui'        OPERATION 1 ACCESS 0
    ADD OPTION aRotina TITLE 'Visualizar'   ACTION 'VIEWDEF.APPG008' OPERATION 2 ACCESS 0
    ADD OPTION aRotina TITLE 'Incluir'      ACTION 'VIEWDEF.APPG008' OPERATION 3 ACCESS 0
    ADD OPTION aRotina TITLE 'Alterar'      ACTION 'VIEWDEF.APPG008' OPERATION 4 ACCESS 0
    ADD OPTION aRotina TITLE 'Excluir'      ACTION 'VIEWDEF.APPG008' OPERATION 5 ACCESS 0
    ADD OPTION aRotina TITLE 'Ferramentas'  ACTION 'U_APPG08OP(1)'   OPERATION 6 ACCESS 0
    ADD OPTION aRotina TITLE 'Insumos'      ACTION 'U_APPG08OP(2)'   OPERATION 6 ACCESS 0
    ADD OPTION aRotina TITLE 'EPIs'         ACTION 'U_APPG08OP(3)'   OPERATION 6 ACCESS 0
    ADD OPTION aRotina TITLE 'Cópia'        ACTION 'VIEWDEF.APPG008' OPERATION 9 ACCESS 0    

Return aRotina

Static Function viewdef

    Local oView     := FWFormView():New()
    Local oModel    := FWLoadModel('APPG008')
    Local oStruct   := FWFormStruct(2,cTabela)

    oView:setModel(oModel)
    oView:addField('IDSZ0VIEW',oStruct,'SZ0MASTER')
    oView:createHorizontalBox('PRINCIPAL',100)
    oView:setOwnerView('IDSZ0VIEW','PRINCIPAL')

Return oView

Static Function modeldef

    Local bPre      := {|x| APPG08PRE(x)}
    Local bPos      := {|x| APPG08POS(x)}
    Local bCom      := {|x| APPG08COM(x)}
    Local bCan      := {|x| APPG08CAM(x)}
    Local bFPre     := {|x,y,w,z| APPG08FPRE(x,y,w,z)}
    Local bFPos     := {|x| APPG08FPOS(x)}
    Local bFLoad    := {|x,y| APPG08FLOA(x,y)}
    Local oStruct   := FWFormStruct(1,cTabela)

    Local oModel

    oModel          := FWFormModel():New('IDMODEL',bPre,bPos,bCom,bCan)

    oModel:addFields('SZ0MASTER',,oStruct,bFPre,bFPos,bFLoad)
    oModel:setDescription("Cadastro de Funcionarios - Controle de ferramentas, insumos e epi's")
    oModel:setPrimaryKey({"Z0_FILIAL","Z0_CODIGO"})

Return oModel

//-- Pre validacao do modelo
Static Function APPG08PRE(oModel)

Return .T.

//-- Pos validacao do modelo
Static Function APPG08POS(oModel)

Return .T.

//-- Execucao do commit
Static Function APPG08COM(oModel)

    FWFormCommit(oModel)

Return .T.

//-- Execucao do cancelamento
Static Function APPG08CAM(oModel)

    FWFormCancel(oModel)

Return .T.    

//-- Pre validacao dos campos
Static Function APPG08FPRE(oModel,cAction,cIdField,xValue)

Return .T. 

//-- Pos validacao dos campos
Static Function APPG08FPOS(oModel)

Return .T.

//-- Carga de dados do modelo
Static Function APPG08FLOA(oModel,lCopy)

    Local aRetorno := FormLoadField(oModel,lCopy)

Return aRetorno    

//-- Controle de ferramentas, insumos e epi's
User Function APPG08OP(nOpc)

    Default nOpc := 1

    Private oDlg, oGet, oBtn
    Private aHeader := fHeader()
    Private aCols   := fCols(nOpc)
    Private nOpca   := 0
    Private nStyle  := GD_INSERT+GD_DELETE+GD_UPDATE
    Private cTitulo := ''

    IF SZ0->Z0_MSBLQL = '1'
        Return MsgStop('Essa operacao nao pode ser executada','Registro bloqueado')
    EndIF    

    IF nOpc = 1
        cTitulo     := 'Ferramentas'
    ElseIF nOpc = 2
        cTitulo     := 'Insumos'
    ElseIF nOpc = 3
        cTitulo     := 'EPIs'
    EndIF            

    ALTERA          := .T.

    oDlg    := TDIALOG():New(0,0,370,1050,cTitulo,,,,,CLR_BLACK,CLR_WHITE,,,.T.)
    
    oGet    := MsNewGetDados():New(010,010,160,520,nStyle,;
            "AllWaysTrue()",;
            "AllWaysTrue()",;
            "+Z1_SEQUEN",;
            Nil,;
            0,;
            9999,;
            "u_appg08c()",;
            Nil,;
            "u_appg08e()",;
            oDlg,;
            aHeader,;
            aCols,,)  

    oBtn    := TBUTTON():New(170,400,"Cancelar"	,oDlg,{||nOpca := 0, oDlg:End()	},50,12,,,,.T.,,'Cancelar'	)
	oBtn    := TBUTTON():New(170,470,"Confirmar",oDlg,{||nOpca := 1, oDlg:End()	},50,12,,,,.T.,,'Confirmar' )

	//-- ativa a interface grafica
	oDlg:activate(,,,.T.,,)  

    IF nOpca = 0
        Return
    EndIF   

    aCols   := oGet:aCols
    aHeader := oGet:aHeader

    //-- Executa a gravacao dos dados
    APPG08GRV(nOpc)    

    ALTERA := .F.              

Return

//-- Valida edicao dos campos
User Function APPG08C

    Local cCampo := strtran(readvar(),'M->','')
    Local xValor := &(readvar())
    Local xVlrAnt:= nil
    Local nReg   := gdFieldGet('R_E_C_N_O_')

    IF nReg = 0
        Return .T.
    EndIF

    SZ1->(dbSetOrder(1),dbGoTo(nReg))
    xVlrAnt := SZ1->&(cCampo)

    do Case

    Case AllTrim(cCampo) = 'R_E_C_N_O_'

        Return .T.

    Case AllTrim(cCampo) = 'Z1_ATUEST'
        
        IF xValor <> SZ1->Z1_ATUEST
            IF Empty(xValor)
                MsgStop('Alteração não permitida','Erro')
                Return .F.
            ElseIF xValor = 'R' .and. .not. Empty(SZ1->Z1_DOCRET)
                MsgStop('Essa alteração não pode ser realizada pois esse registro já gerou movimentação de retirada do estoque.','Erro')
                Return .F.    
            ElseIF xValor = 'S' .and. .not. Empty(SZ1->Z1_DOCDEV)
                MsgStop('Essa alteração não pode ser realizada pois esse registro já gerou movimentação de devolução ao estoque.','Erro')
                Return .F.        
            EndIF    
        EndIF

    Case AllTrim(cCampo) = 'Z1_QTDRET' .Or. AllTrim(cCampo) = 'Z1_RETIRAD'

        IF xValor <> SZ1->&(cCampo) .And. .Not. Empty(SZ1->Z1_DOCRET)
            MsgStop('Essa alteração não pode ser realizada pois esse registro já gerou movimentação de retirada do estoque.','Erro')
            Return .F.
        EndIF    

    Case AllTrim(cCampo) = 'Z1_QTDDEV' .Or. AllTrim(cCampo) = 'Z1_DEVOLUC'

        IF xValor <> SZ1->&(cCampo) .And. .Not. Empty(SZ1->Z1_DOCDEV)
            MsgStop('Essa alteração não pode ser realizada pois esse registro já gerou movimentação de devolução ao estoque.','Erro')
            Return .F.
        EndIF

    Case AllTrim(cCampo) = 'Z1_PRODUTO'

        IF AllTrim(xValor) <> AllTrim(SZ1->Z1_PRODUTO) .And. .Not. Empty(SZ1->Z1_DOCDEV) .Or. .Not. Empty(SZ1->Z1_DOCRET)
            MsgSTop('Essa alteração não pode ser realizada pois esse registro já gerou movimentação de estoque.','Erro')
            Return .F.
        EndIF         

    Endcase    

Return .T.

//-- Valida exclusao de linha
User Function APPG08E
    IF gdFieldGet('R_E_C_N_O_') <> 0
        SZ1->(dbSetOrder(1),dbGoTo(gdFieldGet('R_E_C_N_O_')))
        IF .Not. Empty(SZ1->Z1_DOCDEV) .or. .not. Empty(SZ1->Z1_DOCRET)
            MsgStop('Esse registro gerou movimentacao de estoque e nao pode ser deletado','Erro')
            Return .F.
        EndIF    
    EndIF
Return .T.

//-- Gravacao de dados do controle de ferramentas, insumos e epi's
Static Function APPG08GRV(nOpc)

    Local x,y    := 0
    Local nRecno := 0
    Local lInc   := .T.
    Local cTipo  := ''

    IF nOpc = 1
        cTipo   := 'F'
    ElseIF nOpc = 2
        cTipo   := 'I'
    ElseIF nOpc = 3
        cTipo   := 'E'
    EndIF            

    For x := 1 To Len(aCols)

        nRecno   := GDFieldGet('R_E_C_N_O_',x,,aHeader,aCols) 

        IF nRecno > 0

            lInc := .F.
            SZ1->(dbSetOrder(1),dbGoTo(nRecno))

            IF GDDeleted(x,aHeader,aCols)
                SZ1->(reclock('SZ1',.F.),dbDelete(),msunlock())
                Loop
            EndIF    

        Else

            lInc := .T.
            SZ1->(dbSetOrder(1))

            IF GDDeleted(x,aHeader,aCols)
                Loop
            EndIF    

        EndIF  

        SZ1->(reclock('SZ1',lInc))
            
            SZ1->Z1_FILIAL  := SZ0->Z0_FILIAL
            SZ1->Z1_FUNCION := SZ0->Z0_CODIGO
            SZ1->Z1_TIPO    := cTipo

            For y := 1 To Len(aHeader)

                IF aHeader[y,2] == 'R_E_C_N_O_'
                    Loop
                EndIF

                SX3->(dbSetOrder(2),dbSeek(aHeader[y,2]))    

                IF SX3->X3_CONTEXT == 'V'
                    Loop
                EndIF   

                cCampo := aHeader[y,2]
                xCont  := aCols[x,y]

                SZ1->&(cCampo) := xCont

//              SZ1->&(aHeader[y,2]) := GDFieldGet(AllTrim(aHeader[y,2]),x,,aHeader,aCols)    

            Next 

        SZ1->(msunlock())      

        IF AllTrim(SZ1->Z1_ATUEST) $ 'S|A'

            IF SZ1->Z1_QTDRET > 0 .And. Empty(SZ1->Z1_DOCRET) .And. .Not. Empty(SZ1->Z1_RETIRAD)
                fRequista()
            EndIF

        EndIF

        IF AllTrim(SZ1->Z1_ATUEST) $ 'R|A'

            IF SZ1->Z1_QTDDEV > 0 .And. Empty(SZ1->Z1_DOCDEV) .And. .Not. Empty(SZ1->Z1_DEVOLUC)
                fRetorna()
            EndIF

        EndIF

    Next 

Return

Static Function fRequista(nOpc)

    Local aCab[0]
    Local aItem[0]
    Local aItens[0]
    Local cDocto        := ''
    Local cAliasMov     := getNextAlias()
    Local cPrefixo      := 'RG'

    Default nOpc        := 1

    Private lMsErroAuto := .F.

    IF nOpc = 2
        cPrefixo        := 'DG'
    EndIF

    BeginSQL Alias cAliasMov
        SELECT IsNull(Max(D3_DOC),'RG0000000') D3_DOC FROM %Table:SD3% SD3
        WHERE SD3.%notdel%
        AND D3_FILIAL = %Exp:xFilial('SD3')%
        AND SUBSTRING(D3_DOC,1,2) = %Exp:cPrefixo%
    EndSQL

    (cAliasMov)->(dbEval({|| cDocto := D3_DOC}),dbCloseArea())

    IF Empty(cDocto)
        cDocto := cPrefixo + '0000001'
    Else
        cDocto := cPrefixo + StrZero(Val(Substr(cDocto,3)) + 1,7)
    EndIF 

    IF Empty(SZ1->Z1_PRODUTO)
        Return
    EndIF

    IF .Not. SB1->(dbSetOrder(1),dbSeek(xFilial('SB1')+SZ1->Z1_PRODUTO))
        Return
    EndIF

    IF .Not. SB2->(dbSetOrder(1),dbSeek(xFilial('SB2')+SB1->B1_COD))

        SB2->(reclock('SB2',.T.))
            SB2->B2_FILIAL  := xFilial('SB2')
            SB2->B2_COD     := SZ1->Z1_PRODUTO
            SB2->B2_LOCAL   := SB1->B1_LOCPAD
//          SB2->B2_YNOME   := SB1->B1_DESC
            SB2->B2_LOCALIZ := 'ALMOXARIFADO PA'
        SB2->(msunlock())

    Else

        While SB2->B2_FILIAL = xFilial('SB2') .And. SB2->B2_COD = SB1->B1_COD .And. .Not. SB2->(eof()) 
            
            IF SB2->B2_QATU > 0
                Exit
            EndIF 

            SB2->(dbSkip())

            IF SB2->(eof())
                SB2->(dbSetOrder(1),dbSeek(xFilial('SB2')+SB1->B1_COD))
                Exit
            EndIF

            IF SB2->(B2_FILIAL+B2_COD) <> xFilial('SB2')+SB1->B1_COD
                SB2->(dbSetOrder(1),dbSeek(xFilial('SB2')+SB1->B1_COD))
                Exit
            EndIF

        Enddo 

    EndIF          

    nCustoMov       := SB2->B2_CM1

    IF nOpc = 1
        nCustoMov   := nCustoMov * SZ1->Z1_QTDRET
        cTipoMov    := IIF(nCustoMov <= 0,'505','501')         
    Else
        nCustoMov   := nCustoMov * SZ1->Z1_QTDDEV
        cTipoMov    := IIF(nCustoMov <= 0,'005','001')      
    EndIF        

    aadd(aCab,{"D3_TM",cTipoMov,Nil})

    IF nOpc = 1
        aadd(aCab,{"D3_EMISSAO" ,SZ1->Z1_RETIRAD,Nil})
    Else
        aadd(aCab,{"D3_EMISSAO" ,SZ1->Z1_DEVOLUC,Nil})
    EndIF

    aadd(aCab,{"D3_DOC"     ,cDocto         ,Nil})

    aadd(aItem,{"D3_COD"    ,SZ1->Z1_PRODUTO,Nil})
    aadd(aItem,{"D3_UM"     ,SB1->B1_UM     ,Nil})
    aadd(aItem,{"D3_QUANT"  ,SZ1->Z1_QTDRET ,Nil})
    aadd(aItem,{"D3_CUSTO1" ,nCustoMov      ,NIL})
    aadd(aItem,{"D3_LOCAL"  ,SB2->B2_LOCAL  ,Nil})

    aadd(aItens,aItem)

    MSExecAuto({|x,y,z| mata241(x,y,z)},aCab,aItens,3)

    IF lMsErroAuto
        MostraErro()
    Else
        IF nOpc = 1
            SZ1->(reclock('SZ1',.F.),Z1_DOCRET := cDocto,msunlock())
        Else
            SZ1->(reclock('SZ1',.F.),Z1_DOCDEV := cDocto,msunlock())
        EndIF    
    EndIF      

Return

Static Function fRetorna()
    fRequista(2)
Return

//-- Gera os dados do vetor aHeader do objeto MsNewGetDados
Static Function fHeader()

    Local aHeader[0]

    SX3->(dbSetOrder(1),dbGoTop(),dbSeek(cTabItm))

    While .Not. SX3->(eof()) .And. SX3->X3_ARQUIVO == cTabItm
        
        aTam 		:= TamSX3(SX3->X3_CAMPO)
        
        IF X3Uso(SX3->X3_USADO) .And. .Not. AllTrim(SX3->X3_CAMPO) $ 'Z1_FUNCION|Z1_TIPO'
            aadd(aHeader,{AllTrim(SX3->(X3Titulo())),SX3->X3_CAMPO,PesqPict(cTabItm,SX3->X3_CAMPO,aTam[1]),aTam[1],aTam[2],'',.T.,SX3->X3_TIPO,'',''})
        EndIF
        
        SX3->(dbSkip())

    Enddo

    aadd(aHeader,{"Registro","R_E_C_N_O_","@9",17,0,'',.T.,"N",'',''})

Return aHeader

//-- Gera os dados do vetor aCols do objeto MsNewGetDados
Static Function fCols(nOpc)

    Local aCols[0]
    Local aLinha[0]
    Local cAliasSQL := ''
    Local cTipo     := ''
    Local x

    IF nOpc = 1
        cTipo       := 'F'
    ElseIF nOpc = 2
        cTipo       := 'I'
    ElseIF nOpc = 3
        cTipo       := 'E'
    EndIF

    cAliasSQL       := getNextAlias()

    BeginSQL Alias cAliasSQL
        COLUMN Z1_RETIRAD AS DATE
        COLUMN Z1_DEVOLUC AS DATE
        SELECT *,
        B1_DESC Z1_DESCRIC,
        ISNULL(CONVERT(VARCHAR(2047), CONVERT(VARBINARY(2047), Z1_OBS)),'') Z1OBS
        FROM %Table:SZ1% SZ1
        JOIN %Table:SB1% SB1 ON B1_FILIAL = %Exp:xFilial('SB1')% AND B1_COD = Z1_PRODUTO AND SB1.%notdel%
        WHERE SZ1.%notdel%
        AND Z1_FILIAL  = %Exp:SZ0->Z0_FILIAL%
        AND Z1_FUNCION = %Exp:SZ0->Z0_CODIGO%
        AND Z1_TIPO = %Exp:cTipo%
        ORDER BY Z1_SEQUEN
    EndSQL      

    (cAliasSQL)->(dbGoTop())

    While .Not. (cAliasSQL)->(eof())

        aLinha := {}

        For x := 1 To Len(aHeader)

            IF AllTrim(aHeader[x,2]) == 'Z1_OBS'
                aadd(aLinha,(cAliasSQL)->Z1OBS)
            Else
                aadd(aLinha,(cAliasSQL)->&(aHeader[x,2]))
            EndIF

        Next

        aadd(aLinha,.F.)

        aadd(aCols,aLinha)

        (cAliasSQL)->(dbSkip())

    Enddo   

    (cAliasSQL)->(dbCloseArea())  

    IF Len(aCols) <= 0

        aCols := Array(1,Len(aHeader) + 1)

        For x := 1 To Len(aHeader)

            Do Case
                Case aHeader[x,8] == 'C'
                    aCols[1,x] := Space(aHeader[x,4])
                Case aHeader[x,8] == 'N'
                    aCols[1,x] := 0
                Case aHeader[x,8] == 'D'
                    aCols[1,x] := STOD('')
                Case aHeader[x,8] == 'L'
                    aCols[1,x] := .F.
                OtherWise 
                    aCols[1,x] := ''                
            End Case

            IF AllTrim(aHeader[x,2]) == 'Z1_SEQUEN'
                aCols[1,x]  := '0001'
            EndIF

        Next

    EndIF 

Return aCols
