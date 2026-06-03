#include 'protheus.ch'
#include 'parmtype.ch'

/*/{Protheus.doc} KCNAB
//TODO Funcao para consulta, formatacao e retorno de dados para geracao de boleto/arquivo remessa de cnab
@author Klaus Wolfgram
@since 05/12/2019
@version 1.0
@return cRetorno, variavel com o retorno da informacao solicitada via parametro
@param cOpcao, characters, tipo de informacao solicitada para processamento, podendo ser:
    CONVENIO    - Convenio bancario
    IDEMPRESA   - Identificacao da empresa no banco conforme parametros defidos por cada banco
    NOSSONUMERO - Nosso numero conforme formatacao do banco
    OCORRENCA   - Ocorrencia bancaria. Retorno padrao pelo campo SE1->E1_OCORREN
@type user function
/*/

user function FCNAB(cOpcao,lBoleto,xBanco,xAgenca,xNumConta,xSubConta)

    Local cRetorno      := ''
    Local cRotina       := ''
    Local cBanco        := ''
    Local cAgencia      := ''
    Local cNumConta     := ''
    Local cSubConta     := ''
    Local cDvConta      := ''
    Local lSEE          := .F.
    Local lSA6          := .F.
    
    Default lBoleto     := .F.
    Default cOpcao      := ''
    Default xBanco      := ''
    Default xNumConta   := ''
    Default xSubConta   := ''

    cRotina := FUNNAME()
    
    IF Empty(cOpcao)
        Return
    EndIF  
    
    IF .Not. lBoleto
    
        cBanco      := MV_PAR05
        cAgencia    := MV_PAR06
        cNumConta   := MV_PAR07
        cSubConta   := MV_PAR08
        
    Else
    
        cBanco      := xBanco
        cAgencia    := xAgencia
        cNumConta   := xNumConta
        cSubConta   := xSubConta
        
        IF Select('SA6') <= 0
            
            lSA6 := SA6->(dbSetOrder(1),dbSeek(xFilial('SA6')+cBanco+cAgencia+cNumConta))
            
            IF .Not. lSA6
            
                MsgStop('Cadastro da conta corrente nao encontrado','KCNAB')
                Return ''
                
            EndIF
        
        EndIF
        
        IF Select('SEE') <= 0
            
            lSEE := SEE->(dbSetOrder(RetOrder('SEE','EE_FILIAL+EE_CODIGO+EE_AGENCIA+EE_CONTA+EE_SUBCTA')),;
                    dbSeek(xFilial("SEE")+cBanco+cAgencia+cNumConta+cSubConta))
            
            IF .Not. lSEE
                
                MsgStop('Parametros de Banco nao encontrados','KCNAB')
                Return ''
                
            EndIF
            
        EndIF
            
    EndIF    

    Do Case 

        Case AllTrim(cOpcao) == 'BENEF_CEF'

//          cRetorno := StrTran(PADL(AllTrim(SA6->A6_NUMCON),13)," ","0")
//          cRetorno := StrTran(PADL(AllTrim(SA6->A6_NUMCON),6)," ","0")
            cRetorno := Substr(SEE->EE_CODEMP,1,6)
    
        Case AllTrim(cOpcao) == 'CONVENIO'
            
            cRetorno := StrZero(Val(SEE->EE_CODEMP),20)
            
        Case AllTrim(cOpcao) == 'IDEMPRESA'

            IF SEE->EE_CODIGO = '237'
            
                cCodCart    := StrZero(Val(SEE->EE_CODCART),3)
                cBanco      := AllTrim(SEE->EE_CODIGO)
                cAgencia    := StrZero(Val(SEE->EE_AGENCIA),5)
                cNumConta   := StrZero(Val(SEE->EE_CONTA),7)
                cDvConta    := AllTrim(SEE->EE_DVCTA)

                cRetorno    := '0' + cCodCart + cAgencia + cNumConta + cDvConta

            EndIF
            
        Case AllTrim(cOpcao) == 'NOSSONUMERO'
        
            cRetorno     := IIF(.Not. Empty(SE1->E1_NUMBCO),SE1->E1_NUMBCO,u_fNumBco()) 
            cRetorno     := cRetorno
        
        Case AllTrim(cOpcao) == 'OCORRENCIA'   

            IF Empty(SE1->E1_OCORREN)
                SE1->(reclock('SE1',.F.),E1_OCORREN := '01',msunlock())
            EndIF     
        
            cRetorno     := AllTrim(SE1->E1_OCORREN)    
    
    EndCase  
	
return cRetorno

user function fcb104

    Local cCodB     := ''
    Local cLinhad   := ''

    Local cBanco    := '104'
    Local cMoeda    := '9'
    Local cFator    := IF(Empty(SE1->E1_VENCREA),"0000",StrZero((SE1->E1_VENCREA - CTOD("03/07/2000"))+1000,4))
    Local nValordoc := (SE1->(E1_SALDO - E1_DECRESC + E1_ACRESC) - SomaAbat(SE1->E1_PREFIXO,SE1->E1_NUM,SE1->E1_PARCELA,"R",1,,SE1->E1_CLIENTE,SE1->E1_LOJA))
    Local cValorDoc := strzero(int((nValorDoc) * 100),10) 
    Local cCodCed   := Substr(SEE->EE_CODEMP,1,6)
    Local cDvCed    := Substr(SEE->EE_CODEMP,7,1)
    Local cNumBco   := AllTrim(SEE->EE_CODCART) + AllTrim(SE1->E1_NUMBCO)
    Local cNN1      := Substr(cNumBco,3,3)
    Local cConst1   := Substr(cNumBco,1,1)
    Local cNN2      := Substr(cNumBco,6,3)
    Local cConst2   := Substr(cNumBco,2,1)
    Local cNN3      := Substr(cNumBco,9)
    Local cLivre    := cCodCed + cDvCed + cNN1 + cConst1 + cNN2 + cConst2 + cNN3
    Local cDvLivre  := fdvlivre(cLivre)
    Local cDvGeral  := fdvgeral(cBanco + cMoeda + cFator + cValorDoc + cLivre + cDvLivre) 
    Local cNossoNum := ''
    Local cCampo1, cCampo2,cCampo3,cCampo4,cCampo5,cDv1,cDv2,cDv3,xCampo1,xCampo2,xCampo3    

    cCodb           := cBanco + cMoeda + cDvGeral + cFator + cValorDoc + cLivre + cDvLivre
    
    cCampo1         := cBanco + cMoeda + Substr(cLivre,1,5)
    cDv1            := fdigcampo(cCampo1)
    cCampo1         := cCampo1 + cDv1
    xCampo1         := Transform(cCampo1,'@R 99999.99999')

    cCampo2         := Substr(cLivre,6,10)
    cDv2            := fdigcampo(cCampo2)
    cCampo2         := cCampo2 + cDv2
    xCampo2         := Transform(cCampo2,"@R 99999.999999")

    cCampo3         := Substr(cLivre + cDvLivre,16,10)
    cDv3            := fdigcampo(cCampo3)
    cCampo3         := cCampo3 + cDv3
    xCampo3         := Transform(cCampo3,"@R 99999.999999")

    cCampo4         := cDvGeral

    cCampo5         := cFator + cValorDoc

    cLinhad         := xCampo1 + ' ' + xCampo2 + ' ' + xCampo3 + ' ' + cCampo4 + ' ' + cCampo5
    cNossoNum       := cNumBco + '-' + u_fdigv()

Return {cCodb,cLinhad,cNossoNum}

static function fdigcampo(cCampo)

    Local cDvCampo := ''
    Local X
    Local nAux      := 0
    Local nFator    := 2

    For x := Len(cCampo) To 1 Step -1
        n := (Val(Substr(cCampo,x,1)) * nFator)
        n := IIF(n > 9,Val(Substr(cValToChar(n),1,1)) + Val(Substr(cValToChar(n),2,1)),n)
        nAux += n
        nFator := IIF(nFator = 2,1,2)
    Next

    IF nAux < 10
        cDvCampo := cValTochar(10 - nAux)
    Else  
        n1       := nAux % 10
        n2       := iif(n1 = 0,0,10 - n1)
        cDvCampo := cValToChar(n2)
    EndIF

Return cDvCampo

static function fdvgeral(ccodbar)

    Local cDvGeral := ''
    Local x
    Local nAux      := 0
    Local nFator    := 2

    For x := Len(ccodbar) to 1 Step -1

        nAux += (Val(Substr(ccodbar,x,1)) * nFator)
        nFator++
        nFator := IIF(nFator > 9,2,nFator)

    Next    

    n1 := nAux % 11
    n2 := 11 - n1
    n3 := iif(n2 = 0 .Or. n2 > 9,1,n2)     

    cdvgeral := cvaltochar(n3)

return cdvgeral

static function fdvlivre(clivre)

    Local cdvlivre  := ''
    Local x         := 0
    Local nAux      := 0
    Local nFator    := 2

    For x := Len(cLivre) to 1 Step -1

        nAux += (Val(Substr(cLivre,x,1)) * nFator)
        nFator++
        nFator := IIF(nFator > 9,2,nFator)

    Next 

    n1 := nAux % 11
    n2 := 11 - n1
    n3 := iif(n2 > 9,0,n2)

    cdvlivre := cvaltochar(n3)

return cdvlivre

user function fdigv()

    Local cDigV := ''
    Local x
    
    IF SEE->EE_CODIGO = '104'

        cAux    := AllTrim(SEE->EE_CODCART) + AllTrim(SE1->E1_NUMBCO)
        nFator  := 2
        n1      := 0

        For x := Len(cAux) To 1 Step -1

            n1 += (Val(Substr(cAux,x,1)) * nFator)
            nFator++
            nFator := IIF(nFator > 9,2,nFator)

        Next

        n2      := n1 % 11
        n3      := 11 - n2
        n3      := IIF(n3 > 9,0,n3)

        cDigV   := cValToChar(n3) 

    EndIF

Return cDigV

/*/{Protheus.doc} fNumBco
Gera o nosso numero
@author klaus
@since 06/12/2019
@version 1.0
@return cNumBco, Nosso numero gerado pra cada tipo de banco com DAC
@type static function
/*/
user function fNumBco

    Local cNumBco := ''
    Local cCodCar := ''
    Local cDigVer := ''
    Local cAux    := ''
    Local aAux    := {}
    Local nAux    := 0
    Local nBase   := 0
    Local nFator  := 0
    Local xDac    := Nil
    Local x,y

    cDigVer := ''
    cCodCar := ''
    aAux := {}
    
    Do Case

        Case SEE->EE_CODIGO == '104'

            cCodCart := AllTrim(SEE->EE_CODCART)
            
            cNumBco  := IIF(EMPTY(SEE->EE_NUMBCO),'1',SEE->EE_NUMBCO)
            cNumBco := StrZero(Val(cNumBco),15)

            SEE->(reclock('SEE',.F.),EE_NUMBCO := StrZero(Val(cNumBco) + 1,6))
            SE1->(reclock('SE1',.F.),E1_NUMBCO := cNumBco,msunlock())

        Case SEE->EE_CODIGO == '756'    

            cNumAux := StrZero(Val(SEE->EE_NUMBCO),7)
            
            SEE->(reclocK('SEE',.F.),EE_NUMBCO := StrZero(Val(cNumAux) + 1,6),msunlock())
            
            cAux := AllTrim(SEE->EE_AGENCIA) + StrZero(Val(SEE->EE_CODEMP),10) + cNumAux
            nAux := 0
            aConst := {3,1,9,7}
            y := 1

            For x := 1 To Len(cAux)

                nAux += (Val(Substr(cAux,x,1)) * aConst[y])
                
                y++
                
                IF y > 4
                    y:= 1
                EndIF    

            Next

            nMod := nAux % 11

            IF nMod <= 1
                nAux := 0
            Else    
                nAux := 11 - nMod
            EndIF

            cNumAux += cValToChar(nAux)    
            
            SE1->(reclock('SE1',.F.),E1_NUMBCO := cNumAux,msunlock())
            
            Return cNumAux

        Case SEE->EE_CODIGO == '237'
        
            cCodCart := AllTrim(SEE->EE_CODCART)
            cNumBco  := IIF(Empty(SEE->EE_NUMBCO),StrZero(1,TamSX3('EE_NUMBCO')[1]),SEE->EE_NUMBCO)
        
            SEE->(reclock("SEE",.F.),EE_NUMBCO := Soma1(cNumBco),MsUnlock())
            
            cNumBco  := IIF(Len(cNumBco) <> 11,StrZero(Val(cNumBco),11),cNumBco) 
            cAux     := cNumBco
        
            cNumBco  := cCodCart + cNumBco
            nAux     := Len(cNumBco)
            nBase    := 2
            nFator   := 0
            
            nBase := 2
            _nAux := 0

            For x := 1 To Len(cNumBco)

                _nAux += Val(Substr(cNumBco,x,1)) * nBase
                
                nBase := nBase - 1

                IF nBase = 1
                    nBase := 7
                EndIF    

            Next
            
            nFator   := _nAux

            nResto   := nFator % 11
            
            IF nResto = 0
                xDac     := '0'
            Else
                xDac     := IIF(nResto = 1,'P',cValToChar(11 - nResto))
            EndIF            
            
            cNumBco  := cAux + xDac
            
            SE1->(reclock("SE1",.F.),E1_NUMBCO := cNumBco,MsUnlock())
        
        Case SA6->A6_COD == '341'
        
            IF Empty(SE1->E1_NUMBCO)
                cNumBco := GetNN('341')
                SE1->(reclock("SE1",.F.),E1_NUMBCO := cNumBco,MsUnlock())
            Else    
                IF SE1->E1_PORTADO = '341'
                    cNumBco := SE1->E1_NUMBCO
                Else
                    cNumBco := GetNN('341')
                    SE1->(reclock("SE1",.F.),E1_NUMBCO := cNumBco,MsUnlock())
                EndIF    
            EndIF    
    
    EndCase

return cNumBco

Static Function GetNN(cBanco)

    Local cNN       := '00000001'
    Local cAliasSQL := ''

    Default cBanco = ''

    IF cBanco == '341'

        cAliasSQL := GetNextAlias()

        BeginSQL Alias cAliasSQL
            SELECT IsNull(MAX(E1_NUMBCO),'00000001') E1_NUMBCO
            FROM %Table:SE1% SE1
            WHERE SE1.%notdel%
            AND E1_FILIAL = %Exp:SE1->E1_FILIAL%
            AND E1_PORTADO = '341'
        EndSQL

        (cAliasSQL)->(dbEval({|| cNN := AllTrim(E1_NUMBCO)}),dbCloseArea())

        cNN := IIF(Empty(cNN),'00000001',Soma1(cNN))

    ElseIF cBanco == '237'    

        IF Empty(SE1->E1_NUMBCO)
        
            cAliasSQL := GetNextAlias()

            BeginSQL Alias cAliasSQL
                SELECT IsNull(MAX(E1_NUMBCO),'00000000001') E1_NUMBCO
                FROM %Table:SE1% SE1
                WHERE SE1.%notdel%
                AND E1_FILIAL = %Exp:SE1->E1_FILIAL%
                AND E1_PORTADO = '237'
            EndSQL

            (cAliasSQL)->(dbEval({|| cNN := AllTrim(E1_NUMBCO)}),dbCloseArea())

            cNN     := IIF(Empty(cNN),'00000000001',Soma1(cNN))
            
            SE1->(reclock('SE1',.F.),E1_NUMBCO := cNN, E1_PORTADO := '237',msunlock())

        Else

            IF SE1->E1_PORTADO == '237'
                cNN := SE1->E1_NUMBCO
            Else
            
                cAliasSQL := GetNextAlias()

                BeginSQL Alias cAliasSQL
                    SELECT IsNull(MAX(E1_NUMBCO),'00000000001') E1_NUMBCO
                    FROM %Table:SE1% SE1
                    WHERE SE1.%notdel%
                    AND E1_FILIAL = %Exp:SE1->E1_FILIAL%
                    AND E1_PORTADO = '237'
                EndSQL

                (cAliasSQL)->(dbEval({|| cNN := AllTrim(E1_NUMBCO)}),dbCloseArea())

                cNN     := IIF(Empty(cNN),'00000000001',Soma1(cNN))

                SE1->(reclock('SE1',.F.),E1_NUMBCO := cNN, E1_PORTADO := '237',msunlock())
           
            EndIF

            cNNCart := AllTrim(SEE->EE_CODCART) + cNN
            cNNDig  := BradCDigV(cNNCart)
            cNNAux  := cNN + cNNDig
            cNN     := cNNAux

        EndIF     

    ElseIF cBanco == '756'       

        IF Empty(SE1->E1_NUMBCO)
            
                cAliasSQL := GetNextAlias()

                BeginSQL Alias cAliasSQL
                    SELECT IsNull(MAX(E1_NUMBCO),'00000000001') E1_NUMBCO
                    FROM %Table:SE1% SE1
                    WHERE SE1.%notdel%
                    AND E1_FILIAL = %Exp:SE1->E1_FILIAL%
                    AND E1_PORTADO = '756'
                EndSQL

                (cAliasSQL)->(dbEval({|| cNN := AllTrim(E1_NUMBCO)}),dbCloseArea())

                cNN     := IIF(Empty(cNN),'00000000001',Soma1(cNN))
                
                SE1->(reclock('SE1',.F.),E1_NUMBCO := cNN, E1_PORTADO := '237',msunlock())

        Else

            IF SE1->E1_PORTADO == '756'

                cNN := SE1->E1_NUMBCO

            Else
                
                cAliasSQL := GetNextAlias()

                BeginSQL Alias cAliasSQL
                    SELECT IsNull(MAX(E1_NUMBCO),'00000000001') E1_NUMBCO
                    FROM %Table:SE1% SE1
                    WHERE SE1.%notdel%
                    AND E1_FILIAL = %Exp:SE1->E1_FILIAL%
                    AND E1_PORTADO = '756'
                EndSQL

                (cAliasSQL)->(dbEval({|| cNN := AllTrim(E1_NUMBCO)}),dbCloseArea())

                cNN     := IIF(Empty(cNN),'00000000001',Soma1(cNN))

                SE1->(reclock('SE1',.F.),E1_NUMBCO := cNN, E1_PORTADO := '756',msunlock())
            
            EndIF

        EndIF    

    EndIF    

Return cNN

Static Function BradCDigV(cNNCart)
Local nCnt     := 0
//Local cDigito1 := 0
Local nSoma    := 0
Local nLin     := 0
Local nResto   := 0
//Local nDigitoC := ""
Private aPeso  := {}

  // Calculo digito 1
	nTam := Len(cNNCart) 
	

	GeraPeso(nTam, 7)

	For nCnt := nTam To 1 Step -1 		 
		nLin ++
		nSoma += Val(SUBS(cNNCart, nCnt, 01)) * aPeso[nLin, 1]		
	Next nCnt

	
	nResto := nSoma % 11 
	
	If nResto == 1
		cDigitoC := "P"
		Return(cDigitoC)
	ElseIf nResto <=0
		cDigito:="0"
	Else
		cDigito := 11 - (nSoma % 11)
		cDigito := cvaltochar(cDigito)
	Endif

Return(cDigito)
	
Static Function GeraPeso(nTamNSN, nBase)

Local nVal  := 1
Local nCount := 0

  For nCount := 1 to nTamNSN
  	nVal ++
  	If nVal <= nBase
  		aAdd(aPeso,{nVal})
  	Else
  		aAdd(aPeso,{2})
  		nVal := 2  		
  	EndIf  	  
  Next nCount 
	
Return(aPeso)

Function U_JUR237

    Local nJur := getMV('ZZ_JURBRAD') / 100
    Local nVlr := ROUND(SE1->E1_SALDO * nJur,2) * 100
    Local cVlr := strzero(nVlr,13)

return cVlr

