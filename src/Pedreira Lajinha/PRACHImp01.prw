#Include 'Protheus.ch'
#Include 'FWMVCDef.ch'

/*/{Protheus.doc} PRACHI01

Importacao de Naturezas

@author Thierry Pereira 
@since 13/02/2023

/*/

User Function PRACHIMP01()

    Local aRet			:= {}
	Local aArea         := GetArea()

	SaveInter()

    If ParamBox({	{6,"Selecione Arquivo",PadR("",150),"",,"", 90 ,.T.,"Importacao Naturezas","",GETF_LOCALHARD+GETF_LOCALFLOPPY+GETF_NETWORKDRIVE}},;
            "Importacao Naturezas Pratica Chile",@aRet)

        MsgRun("Lendo produtos arquivo csv...", "Titulo", {|| PraPrdImp01( lEnd, aRet[1] ) })

    EndIf

    RestInter()

	RestArea(aArea)

Return

//--------------------------------------------------
	/*/{Protheus.doc} PraNatImp01
	Importa registros e grava naturezas 
	
    @author Thierry Pereira
    @since 13/02/2023
	 
	@return 
	/*/
//--------------------------------------------------

Static Function PranatImp01(lEnd, cArq)
	
	Local aArea       := GetArea()
	Local aCampos     := {}
	Local aDados      := {}
    //Local aAuto       := {}
	Local lPrim       := .T.
	Local cLinha      := ""
	Local nTotal      := 0
	Local nTot2       := 0
	Local nNumCob     := 0
	Local nx          := 0
    Local lRet        := .T.
    Local nLoop       := 0
    Local cMsgErro    := ''
    Local aErrPCAuto  := {}
    //Local aAI0Auto    := {}
    Local aProd       := {}
    Local lRetorno    := .F.
    Local nConta      := 0
	
    Private lMsErroAuto     as logical
	Private lMsHelpAuto	    as logical
	Private lAutoErrNoFile  as logical
	Private aErro     := {}
	Private HrIn      := Time()    
	Private HrFin
	Private aErros    := {}

    lMsErroAuto 	:= .F.
	lMsHelpAuto		:= .T.
	lAutoErrNoFile	:= .T.

 
	If !File(cArq)
		MsgStop("O arquivo "  + cArq + " nao foi encontrado. A importacao sera abortada!","ATENCAO")
		Return
	EndIf
 
	FT_FUSE(cArq)
	FT_FGOTOP()

	nTot2 := FT_FLASTREC()

	While !FT_FEOF()

		nNumCob := nNumCob + 1

		cLinha := FT_FREADLN()
 
		If lPrim
			aCampos := Separa(cLinha,";",.T.)
			lPrim := .F.
		Else
			AADD(aDados,Separa(cLinha,";",.T.))
		EndIf
 
		FT_FSKIP()
	EndDo

	nTotal := Len(aDados)

    For nx := 1 To Len(aDados)

        ConfirmSx8("AI0", "AI0_COD")

        aProd :=       {{'AI0_FILIAL'     ,xFilial("AI0")                                                                        ,Nil},;
                        {'AI0_COD'        ,Alltrim(aDados[nx][1])                                                                ,Nil},;
                        {'AI0_EMABOL'      ,Alltrim(aDados[nx][2])                                                                ,Nil}}
                        

        MSExecAuto({|x,y| Fina010(x,y)},aProd,3)
            
        If lMsErroAuto  

            lRet := lMsErroAuto

            If lMsErroAuto
                DisarmTransaction()
            EndIf

            Conout("Email não cadastrado!")

            aErrPCAuto	:= GETAUTOGRLOG()
            cMsgErro	:= ""

            For nLoop := 1 To Len(aErrPCAuto)
                cMsgErro += EncodeUTF8(StrTran(Alltrim(aErrPCAuto[nLoop]),CRLF,''))
            Next
            Conout(cMsgErro)

           FWAlertError(cMsgErro, "Erro")
            
        Else

            nConta ++

            ConfirmSx8()

            Conout("Email incluido com sucesso!")
            
        EndIf

        aProd := {}

        lMsErroAuto := .F.

    Next

	RestArea(aArea)

    FWAlertSuccess("Total de Email Cadastrados: " + cValTochar(nConta) , "Email")

Return lRetorno

