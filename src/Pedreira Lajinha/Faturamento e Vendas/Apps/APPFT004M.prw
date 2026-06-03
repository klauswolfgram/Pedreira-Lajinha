#include 'totvs.ch'
#include 'fileio.ch'
#include "fwmvcdef.ch"

/*/{Protheus.doc} APPFT004M (Antigo APPFT003M)
	Programa de manutenção estimo modelo 3 em MVC para atualização do registro de pesagem quando nao houver gerado pedido de vendas.
	@type  User Function 
	@author Klaus Wolfgram
	@since 22/07/2022
	@version 1.0
	/*/
User Function APPFT04M()
    
    Private aRotina := menudef()
    Private oBrowse := fwMBrowse():new()

    oBrowse:setAlias("SZ4")
    oBrowse:setDescription("Cadastro de registros de pesagens")
    oBrowse:setExecuteDef(4)
    oBrowse:setUseFilter(.T.)
    oBrowse:activate()	

Return 

Static Function menudef

    Local aRotina[0]

    ADD OPTION aRotina TITLE 'Pesquisar'    ACTION 'axPesqui'        	OPERATION 1 ACCESS 0
    ADD OPTION aRotina TITLE 'Visualizar'   ACTION 'VIEWDEF.APPFT004M' 	OPERATION 2 ACCESS 0
    ADD OPTION aRotina TITLE 'Alterar'      ACTION 'VIEWDEF.APPFT004M' 	OPERATION 4 ACCESS 0  

Return aRotina

Static Function viewdef

    Local oModel    := fwLoadModel('APPFT004M')
    Local oStruct   := fwFormStruct(2,"SZ3")
	Local oStrItm	:= fwFormStruct(2,"SZ4")
    Local oView     := fwFormView():New()

    oView:setModel(oModel)
    
	oView:addField('SZ3VIEW',oStruct,'SZ3MASTER')
	oView:addGrid('SZ4VIEW' ,oStrItm,'SZ4DETAIL')
    
	oView:createHorizontalBox('PRINCIPAL',30)
	oView:createHorizontalBox('PESAGENS' ,70)

	oView:setOwnerView('SZ3VIEW','PRINCIPAL')
	oView:setOwnerView('SZ4VIEW','PESAGENS' )
    
	oView:setOwnerView('SZ3VIEW','PRINCIPAL')

Return oView

Static Function modeldef

    Local oStruct   := fwFormStruct(1,"SZ3")
	Local oStrItm	:= fwFormStruct(1,"SZ4")
    Local oModel
	Local bPre		:= {| | .T.}
	Local bPos		:= {| | .T.}
	Local bCom		:= {|o| U_APPFT04C(1,o)}
	Local bCan		:= {|o| U_APPFT04C(2,o)}

    Local aAuxTrig  := array(0) 

    aAuxTrig        := fwStruTrigger('Z4_PRODUTO','Z4_DESCRIC'  ,"U_APPFT04T(1)",.F.,,,)
    oStrItm:addTrigger("Z4_PRODUTO" ,"Z4_DESCRIC",{|| .T.},aAuxTrig[4])

    aAuxTrig        := fwStruTrigger('Z4_PRODUTO','Z4_PRECO'    ,"U_APPFT04T(2)",.F.,,,)
    oStrItm:addTrigger("Z4_PRODUTO" ,"Z4_PRECO"  ,{|| .T.},aAuxTrig[4]) 

    aAuxTrig        := fwStruTrigger('Z4_PRODUTO','Z4_TOTAL'    ,"U_APPFT04T(3)",.F.,,,)
    oStrItm:addTrigger("Z4_PRODUTO" ,"Z4_TOTAL"  ,{|| .T.},aAuxTrig[4]) 

    aAuxTrig        := fwStruTrigger('Z4_PESO','Z4_TOTAL'       ,"U_APPFT04T(3)",.F.,,,)
    oStrItm:addTrigger("Z4_PESO"    ,"Z4_TOTAL"  ,{|| .T.},aAuxTrig[4])

    aAuxTrig        := fwStruTrigger('Z4_PRECO','Z4_TOTAL'      ,"U_APPFT04T(3)",.F.,,,)
    oStrItm:addTrigger("Z4_PRECO"   ,"Z4_TOTAL"  ,{|| .T.},aAuxTrig[4])                

    oModel          := mpFormModel():new('SZ3MODEL',bPre,bPos,bCom,bCan)

    oModel:addFields('SZ3MASTER',,oStruct)
	
    oModel:addGrid('SZ4DETAIL','SZ3MASTER',oStrItm)

	oModel:setPrimaryKey({"Z3_FILIAL","Z3_CODIGO"})
	
    oModel:setRelation('SZ4DETAIL',{{'Z4_FILIAL','xFilial("SZ4")'},{'Z4_CODIGO','Z3_CODIGO'}},SZ4->(indexKey(1)))
    
    oModel:setDescription("Cadastro de registros de pesagem")

    oModel:getModel('SZ4DETAIL'):setOptional(.T.)
    oModel:getModel('SZ4DETAIL'):setDescription('Itens')
	oModel:getModel('SZ4DETAIL'):setUniqueLine({'Z4_ITEM'})

Return oModel

/*/{Protheus.doc} APPFT04C
    Programa para commit ou cancelamento de gravacao
    @type  User Function 
    @author Klaus Wolfgram
    @since 23/07/2022
    @version 1.0
    /*/
User Function APPFT04C(nOpc,oModel)

    Local x         := 0
    Local nTotal    := 0

    IF nOpc = 1

        For x := 1 To oModel:getModel('SZ4DETAIL'):length()

            oModel:getModel('SZ4DETAIL'):goLine(x)
            nTotal += oModel:getModel('SZ4DETAIL'):getValue('Z4_TOTAL')

        Next

        oModel:getModel('SZ3MASTER'):setValue('Z3_TOTAL',nTotal)
        
        return fwFormCommit(oModel)

    ElseIF nOpc = 2

        return fwFormCancel(oModel)

    EndIF        
    
Return 

/*/{Protheus.doc} APPFT04T
    Funcao auxiliar para uso em gatilho
    @type  User Function 
    @author Klaus Wolfgram
    @since 23/07/2022
    @version 1.0
    /*/
User Function APPFT04T(nOpc)

    Local xRet := nil

    IF nOpc = 1 //-- descricao

        xRet := ''
        
        IF empty(fwFldGet('Z4_PRODUTO'))
            return xRet
        EndIF

        IF SB1->(dbSetOrder(1),dbSeek(xFilial(alias())+fwFldGet('Z4_PRODUTO')))
            xRet := alltrim(substr(SB1->B1_DESC,1,tamSX3('Z4_DESCRIC')[1]))
        EndIF     

    ElseIF nOpc = 2 //-- Preco

        xRet := 0

        IF empty(fwFldGet('Z4_PRODUTO'))
            return xRet
        EndIF    

        IF SB1->(dbSetOrder(1),dbSeek(xFilial(alias())+fwFldGet('Z4_PRODUTO')))
            xRet := SB1->B1_PRV1
        EndIF   

        IF .not. isInCallStack('U_APPFT003')
            return xRet
        EndIF 

        IF empty(cCodTab)
            return xRet
        EndIF    

        IF .not. DA0->(dbSetOrder(1),dbSeek(xFilial(alias())+cCodTab))   
            return xRet
        EndIF

        IF .not. DA1->(dbSetOrder(1),dbSeek(xFilial(DA0->(DA0_FILIAL+DA0_CODTAB)+SB1->B1_COD)))
            xRet := DA1->DA1_PRCVEN
            return xRet
        EndIF          

    ElseIF nOpc = 3 //-- Valor

        xRet    := 0

        IF empty(fwFldGet('Z4_PRODUTO'))
            return xRet
        EndIF

        nPeso   := fwFldGet('Z4_PESO' )
        nPreco  := fwFldGet('Z4_PRECO')
        nValor  := nPeso * nPreco

        xRet    := round(nValor,2)

        return xRet

    EndIF
    
Return xRet
