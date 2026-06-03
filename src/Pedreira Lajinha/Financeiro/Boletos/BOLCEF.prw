#include "rwmake.ch"
#include "protheus.ch" 
#include "topconn.ch"
#define DMPAPER_A4 9

/*/
{Protheus.doc} User Function BOLCEF
Programa para impressao de boleto bancario do CAIXA para empresa Andrade S/A.
@type  user function
@author Klaus Wolfgram
@since 11/02/2020
@version 1.0
@param _cFilTit     , Character, codigo da filial onde o titulo esta registrado.
@param _cPrefixo    , Character, prefixo do titulo.
@param _cTitulo     , Character, numero do titulo.
@param _cBanco      , Character, codigo do banco para impressao do boleto (104).
@param _cAgencia    , Character, numero da agencia bancaria.
@param _cConta      , Character, numero da conta bancaria.
@param _cSubConta   , Character, numero da subconta para busca do registro de parametrizacao na tabela SEE.
/*/

User Function BOLCEF(xFilTit,xPrefixo,xTitulo,xBanco,xAgencia,xConta,xSubConta)
    
    //LOCAL nOpc            := 0
    Local lDesativ          := .F.

    PRIVATE Exec            := .F.  
    Private aDocOrigem      := {}  
    Private aDadosTit       := {}
    Private _cQuery         := ""

    Private cTipo           := ""
    Private lRotinaBol      := .F.

    Private aTitulos        := {}

    Default xFilTit        := cFilAnt
    Default xPrefixo       := ''
    Default xTitulo        := ''
    Default xBanco         := ''
    Default xAgencia       := ''
    Default xConta         := ''
    Default xSubConta      := ''

    Private _cFilTit         := xFilTit
    Private _cPrefixo        := xPrefixo
    Private _cTitulo         := xTitulo
    Private _cBanco          := xBanco
    Private _cAgencia        := xAgencia
    Private _cConta          := xConta
    Private _cSubConta       := xSubConta

    If lDesativ
        Return MsgInfo('Impressao de boleto desativado temporariamente','Atencao')
    Endif   

    cPerg     := "BOLCEF"
    
    IF Empty(_cTitulo)
    
        ValidPerg()
        
        IF !Pergunte(cPerg,.T.)
            Return .F.
        EndIF   
        
    Else

        cPerg := 'SEEBOLCEF'
        Pergunte(cPerg,.T.)
         
        _cBanco     := MV_PAR01 
        _cAgencia   := MV_PAR02
        _cConta     := MV_PAR03
        _cSubConta  := MV_PAR04

        cPerg       := 'BOLCEF'
        Pergunte(cPerg,.F.)

        MV_PAR01    := _cPrefixo
        MV_PAR02    := _cTitulo
        MV_PAR03    := ""
        MV_PAR04    := "ZZZ"
        MV_PAR05    := _cBanco
        MV_PAR06    := _cAgencia
        MV_PAR07    := _cConta
        MV_PAR08    := _cSubConta
        
        /*/
        IF Empty(MV_PAR05) .Or. Empty(MV_PAR06) .Or. Empty(MV_PAR07) .Or. Empty(MV_PAR08)
            Pergunte(cPerg,.T.)
        EndIF 
        /*/   
    
    EndIF   

    SA6->(dbSetOrder(1))

    IF .Not. SA6->(dbSeek(xFilial('SA6',_cFilTit)+MV_PAR05+MV_PAR06+MV_PAR07))
        Return MsgStop('Banco/Agencia/Conta nao encontrados','Erro')
    EndIF

    SEE->(dbSetOrder(1))

    IF .Not. SEE->(dbSeek(xFilial('SEE',_cFilTit)+MV_PAR05+MV_PAR06+MV_PAR07+MV_PAR08))
        Return MsgStop('Paramentros de Bancos (SEE) nao encontrados','Erro')
    EndIF    
   
   _cQuery := ""
   _cQuery += CRLF + "UPDATE  "                 +   RetSqlName("SE1")+" "
   _cQuery += CRLF + "SET E1_PORTADO = '"       +   MV_PAR05    +   "', E1_AGEDEP = '"  +   MV_PAR06    +   "', E1_NUMCON = '"  +   MV_PAR07    +   "' "
   _cQuery += CRLF + "WHERE "                               
   _cQuery += CRLF + "E1_FILIAL     = '"        +   _cFilTit            +"' AND "
   _cQuery += CRLF + "E1_PARCELA  BETWEEN '"    +   MV_PAR03            +"' AND '" + MV_PAR04 + "' AND "
   _cQuery += CRLF + "E1_NUM        = '"        +   MV_PAR02            +"' AND "
   _cQuery += CRLF + "E1_PREFIXO  = '"          +   MV_PAR01            +"' AND "
   _cQuery += CRLF + "D_E_L_E_T_  = ' ' "    
                            
// TcSqlExec(_cQuery)
// TcSqlExec("Commit")  
aTitulos := SelTitulos(_cFilTit)

IF Len(aTitulos) = 0
    Return
EndIF    

//
CRIA_MV()
//
Private nCB1Linha   := GETMV("PV_BOL_LI1") //14.5
Private nCB2Linha   := GETMV("PV_BOL_LI2") //26.1
Private nCBColuna   := GETMV("PV_BOL_COL") //1.5
Private nCBLargura  := GETMV("PV_BOL_LAR") //0.0280
Private nCBAltura   := GETMV("PV_BOL_ALT") //1.4
//
DbselectArea("SE1")
DbSetOrder(1)
//
Processa({|lEnd|MontaRel(aTitulos)})
//
Return Nil

//-- Monta a estrutura de impressao
Static Function MontaRel(aTitulos)
LOCAL   oPrint
LOCAL   n := 0
LOCAL x
LOCAL aBitmap := "\system\logo_cef.bmp"

LOCAL aDadosEmp    := { AllTrim(SM0->M0_NOMECOM)                                        ,; //[1]Nome da Empresa
"-"+SM0->M0_ENDCOB                                                                      ,; //[2]Endereco
"-"+AllTrim(SM0->M0_BAIRCOB)+", "+AllTrim(SM0->M0_CIDCOB)+", "+SM0->M0_ESTCOB           ,; //[3]Complemento
"CEP: "+Subs(SM0->M0_CEPCOB,1,5)+"-"+Subs(SM0->M0_CEPCOB,6,3)                           ,; //[4]CEP
"PABX/FAX: "+SM0->M0_TEL                                                                ,; //[5]Telefones
"- CNPJ: "+Subs(SM0->M0_CGC,1,2)+"."+Subs(SM0->M0_CGC,3,3)+"."+                         ;  //[6]
Subs(SM0->M0_CGC,6,3)+"/"+Subs(SM0->M0_CGC,9,4)+"-"+                                    ;  //[6]
Subs(SM0->M0_CGC,13,2)                                                                  ,; //[6]CGC
"I.E.: "+Subs(SM0->M0_INSC,1,3)+"."+Subs(SM0->M0_INSC,4,3)+"."+                         ;  //[7]
Subs(SM0->M0_INSC,7,3)+"."+Subs(SM0->M0_INSC,10,3)                                      }  //[7]I.E

LOCAL aDatSacado
LOCAL aBolText     := {"PREFERENCIALMENTE NAS CASAS LOTERICAS ATE O VALOR LIMITE" ,;
"SAC CAIXA: 0800 726 0101 (informações, reclamações, sugestões e elogios)."     ,;   
"Para pessoas com deficiência auditiva ou de fala: 0800 726 2492. Ouvidoria: 0800 725 7474. caixa.gov.br."                                                                              ,; 
""                                                                              ,;
""                                                                              ,;
""                                                                              ,;
"PROTESTAR APOS 05 DIAS DO VENCIMENTO"                                          ,;
"PREZADO CLIENTE, NAO UTILIZE DOC,TED, TRANSFERENCIA OU DEPOSITO BENEFICIARIO"      ,;
"SIMPLES COMO FORMA DE PAGAMENTO. NOSSO SISTEMA Nï¿½O IDENTIFICA ESTES PAGAMENTOS"} 

LOCAL i            := 1
LOCAL CB_RN_NN     := {}
//LOCAL nRec         := 0
LOCAL _nVlrAbat    := 0
LOCAL cParcela     := ""

Private aDadosBanco

oPrint:= TMSPrinter():New( "Boleto Laser" )
oPrint:SetPortrait() // ou SetLandscape()
oPrint:setup()
oPrint:setPaperSize(DMPAPER_A4) //-- Seta o tamanho do papel
oPrint:StartPage()   // Inicia uma nova Pagina
    
For x := 1 To Len(aTitulos)

    SE1->(dbSetOrder(1))
    SE1->(dbGoTo(aTitulos[x]))

    DO CASE
        CASE SE1->E1_PARCELA == "A"
            cParcela := "1"
        CASE SE1->E1_PARCELA == "B"
            cParcela := "2"
        CASE SE1->E1_PARCELA == "C"
            cParcela := "3"
        CASE SE1->E1_PARCELA == "D"
            cParcela := "4"
        CASE SE1->E1_PARCELA == "E"
            cParcela := "5"
        CASE SE1->E1_PARCELA == "F"
            cParcela := "6"
        CASE SE1->E1_PARCELA == "G"
            cParcela := "7"
        CASE SE1->E1_PARCELA == "H"
            cParcela := "8"
        CASE SE1->E1_PARCELA == "I"
            cParcela := "9"
        OTHERWISE
            cParcela := "0"
    ENDCASE

    //Posiciona o SA1 (Cliente)
    DbSelectArea("SA1")
    DbSetOrder(1)
    DbSeek(xFilial()+SE1->E1_CLIENTE+SE1->E1_LOJA,.T.)

    DbSelectArea("SE1")
        
    aDadosBanco  := {"104"                                  ,;     // [1]Numero do Banco
    "CAIXA"                                                 ,;     // [2]Nome do Banco
    SA6->A6_AGENCIA                                         ,;     // [3]Agencia
    SA6->A6_NUMCON                                          ,;     // [4]Conta Corrente
    SA6->A6_DVCTA                                           ,;     // [5]DÃ­gito da conta corrente
    AllTrim(SEE->EE_CODCART)                                ,;     // [6]Codigo da Carteira
    SA6->A6_DVAGE                                           }      // [7]Digito da agencia
    
    If Empty(SA1->A1_ENDCOB)
    
        aDatSacado   := {AllTrim(SA1->A1_NOME)              ,;    // [1]Razao Social
        AllTrim(SA1->A1_COD )+"-"+SA1->A1_LOJA              ,;    // [2]Codigo
        AllTrim(SA1->A1_END )+"-"+AllTrim(SA1->A1_BAIRRO)   ,;    // [3]Endereco
        AllTrim(SA1->A1_MUN )                               ,;    // [4]Cidade
        SA1->A1_EST                                         ,;    // [5]Estado
        SA1->A1_CEP                                         ,;    // [6]CEP
        SA1->A1_CGC                                         }     // [7]CGC

    Else

        aDatSacado   := {AllTrim(SA1->A1_NOME)              ,;   // [1]Razao Social
        AllTrim(SA1->A1_COD )+"-"+SA1->A1_LOJA              ,;   // [2]Codigo
        AllTrim(SA1->A1_ENDCOB)+"-"+AllTrim(SA1->A1_BAIRROC),;   // [3]Endereco
        AllTrim(SA1->A1_MUNC)                               ,;   // [4]Cidade
        SA1->A1_ESTC                                        ,;   // [5]Estado
        SA1->A1_CEPC                                        ,;   // [6]CEP
        SA1->A1_CGC                                         }    // [7]CGC

    Endif
    
    //Valida o preenchimento da agencia/conta de Impressao do boleto de titulos importados
    If Empty(aDadosBanco[3]) .And. SE1->E1_TIPO = 'NF '
        
        If Select('SA6') < 1
            SA6->(dbSelectArea('SA6'))
        Endif
        
        SA6->(dbSetOrder(1))
        
        SA6->(dbSeek(xFilial('SA6')+'341'))
            
        aDadosBanco[3] := AllTrim(SA6->A6_AGENCIA)
        aDadosBanco[4] := AllTrim(SA6->A6_NUMCON)
        aDadosBanco[5] := AllTrim(SA6->A6_DVCTA)
        
    Endif

    IF SE1->E1_PORTADO <> '104'
    
        RecLock("SE1",.F.)

            SE1->E1_NUMBCO  := ""
            SE1->E1_PORTADO := SA6->A6_COD
            SE1->E1_AGEDEP  := SA6->A6_AGENCIA
            SE1->E1_NUMCON  := SA6->A6_NUMCON

        MsUnlock()  

    EndIF
    
//  _cNossoNum      := getNN('104',AllTrim(SEE->EE_CODCART))
    _cNossoNum      := SE1->E1_NUMBCO
    IF Empty(SE1->E1_NUMBCO)
        u_fNumBco()
    EndIF    
    
    cNossoNum       := AllTrim(SEE->EE_CODCART) + StrZero(Val(SE1->E1_NUMBCO),15)
    _cNossoNum      := cNossoNum
    
    DbSelectArea("SE1") 
    
    _nVlrAbat       :=  SomaAbat(SE1->E1_PREFIXO,SE1->E1_NUM,SE1->E1_PARCELA,"R",1,,SE1->E1_CLIENTE,SE1->E1_LOJA)
    _nVlrAbat       += SE1->E1_DECRESC
    
    /*/
    cCodBarras      := codBarras()[1]
    cLinhaDig       := codBarras()[2]
    cNossoNum       := AllTrim(SEE->EE_CODCART) + StrZero(Val(SE1->E1_NUMBCO),15) + '-' + dvNumbco()[2]
    /*/

    aRetCB          := u_fcb104()
    cCodBarras      := aRetCB[1]
    cLinhaDig       := aRetCB[2]
    cNossoNum       := aRetCB[3]
    
    CB_RN_NN        := {cCodBarras,cLinhaDig,cNossoNum}

    nTaxaJur        := ((E1_SALDO + E1_ACRESC - _nVlrAbat) * (E1_PORCJUR / 100))

    aDadosTit       := {   E1_NUM+"-"+E1_PARCELA                    ,;  // [1] Numero do tï¿½tulo
                                E1_EMISSAO                          ,;  // [2] Data da emissï¿½o do tï¿½tulo
                                Date()                              ,;  // [3] Data da emissï¿½o do boleto
                                Datavalida(E1_VENCTO,.T.)           ,;  // [4] Data do vencimento
                                (E1_SALDO + E1_ACRESC - _nVlrAbat)  ,;  // [5] Valor do tï¿½tulo
                                CB_RN_NN[3]                         ,;  // [6] Nosso Numero (Ver fï¿½rmula para calculo)
                                E1_PREFIXO                          ,;  // [7] Prefixo da NF
                                'DM'                                ,;  // [8] Tipo do Titulo
                                nTaxaJur                            ,;  // [9] Taxa Permanencia diaria
                                2                                   ,}  // [10] Taxa de Juros

    _cAuxNNum       := Substr(AllTrim(CB_RN_NN[3]),4)
    
    //-- Executa o preenchimento dos dados do relatorio e a impressao
    Impress(oPrint,aBitmap,aDadosEmp,aDadosTit,aDadosBanco,aDatSacado,aBolText,CB_RN_NN)
    
    aDocOrigem := {}
    n := n + 1
    
    dbSkip()
    IncProc()
    i := i + 1

Next x

oPrint:EndPage()     // Finaliza a Pagina

If cTipo == "C"
    oPrint:Print()
Else
    oPrint:Preview()     // Visualiza antes de imprimir
EndIf

Return nil

//-- Programa de preencimento dos dados do formulario e impressao
Static Function Impress(oPrint,aBitmap,aDadosEmp,aDadosTit,aDadosBanco,aDatSacado,aBolText,CB_RN_NN)

LOCAL oFont2n
LOCAL oFont6n
LOCAL oFont8  
Local oFont8n
LOCAL oFont9
LOCAL oFont10
LOCAL oFont15n
LOCAL oFont16
LOCAL oFont16n
LOCAL oFont14n
LOCAL oFont24
LOCAL i := 0 
LOCAL _nCol    := 0

LOCAL oBrush
LOCAL CNN
//
aBmp 	    := "\system\logo_cef.bmp"
aBmp2 	    := "\system\logo_cef.bmp"
//
oFont2n     := TFont():New("Times New Roman",,10,,.T.,,,,,.F. )
oFont8      := TFont():New("Arial",9,8 ,.T.,.F.,5,.T.,5,.T.,.F.)
oFont8n     := TFont():New("Arial",9,8 ,.T.,.T.,5,.T.,5,.T.,.F.)
oFont9      := TFont():New("Arial",9,9 ,.T.,.F.,5,.T.,5,.T.,.F.)
oFont10     := TFont():New("Arial",9,10,.T.,.T.,5,.T.,5,.T.,.F.)
oFont14n    := TFont():New("Arial",9,14,.T.,.F.,5,.T.,5,.T.,.F.)
oFont15n    := TFont():New("Arial",9,15,.T.,.T.,5,.T.,5,.T.,.F.)
oFont16     := TFont():New("Arial",9,16,.T.,.T.,5,.T.,5,.T.,.F.)
oFont16n    := TFont():New("Arial",9,16,.T.,.T.,5,.T.,5,.T.,.F.)
oFont24     := TFont():New("Arial",9,24,.T.,.T.,5,.T.,5,.T.,.F.)
//
oBrush      := TBrush():New("",5)//4
//
oPrint:StartPage()   // Inicia uma nova Pagina
//

// LOGOTIPO
If File(aBmp2)
	oPrint:SayBitmap( 0040,0100,aBmp2,0175,0100 )
Else
	oPrint:Say  (0084,100,"CAIXA",oFont15n )	// [2]Nome do Banco
EndIf

oPrint:Say  (0084,1860,"Comprovante de Entrega"                                 ,oFont10)
oPrint:Line (0150,100,0150,2300)
oPrint:Say  (0150,100 ,"Beneficiario"                                           ,oFont8)
oPrint:Say  (0200,100 ,Alltrim(aDadosEmp[1])                                    ,oFont6n) //Nome + CNPJ
oPrint:Say  (0150,1060,"Agencia/Codigo Beneficiario"                            ,oFont8)
cAgeConv := AllTrim(SEE->EE_AGENCIA) + '/' + substr(SEE->EE_CODEMP,1,6) + '-' + substr(SEE->EE_CODEMP,7,1)
oPrint:Say  (0200,1060,cAgeConv,oFont10)
oPrint:Say  (0150,1510,"Nro.Documento"                                          ,oFont8)

cNrDocto := AllTrim(SE1->E1_PREFIXO) + '-'
cNrDocto += AllTrim(SE1->E1_NUM)

IF .Not. Empty(SE1->E1_PARCELA)
    cNrDocto += '/' + AllTrim(SE1->E1_PARCELA)
EndIF    

oPrint:Say  (0200,1510,cNrDocto, oFont10) //Prefixo +Numero+Parcela
oPrint:Say  (0250,100 ,"Pagador"                                                ,oFont8)
oPrint:Say  (0300,100 ,aDatSacado[1]                                            ,oFont8) //Nome
oPrint:Say  (0250,1060,"Vencimento"                                             ,oFont8)
oPrint:Say  (0300,1060,DTOC(aDadosTit[4])                                       ,oFont10)
oPrint:Say  (0250,1510,"Valor do Documento"                                     ,oFont8)
oPrint:Say  (0300,1560,AllTrim(Transform(aDadosTit[5],"@E 999,999,999.99"))     ,oFont10)
oPrint:Say  (0400,0100,"Recebi(emos) o bloqueto/titulo"                         ,oFont8)
oPrint:Say  (0450,0100,"com as caracteristicas acima."                          ,oFont8)
oPrint:Say  (0350,1060,"Data"                                                   ,oFont8)
oPrint:Say  (0350,1410,"Assinatura"                                             ,oFont8)
oPrint:Say  (0450,1060,"Data"                                                   ,oFont8)
oPrint:Say  (0450,1410,"Entregador"                                             ,oFont8)

oPrint:Line (0250, 100,0250,1900 )
oPrint:Line (0350, 100,0350,1900 )
oPrint:Line (0450,1050,0450,1900 )
oPrint:Line (0550, 100,0550,2300 )

oPrint:Line (0550,1050,0150,1050 )
oPrint:Line (0550,1400,0350,1400 )
oPrint:Line (0350,1500,0150,1500 )
oPrint:Line (0550,1900,0150,1900 )

oPrint:Say  (0165,1910,"(  ) Mudou-se"                                          ,oFont8)
oPrint:Say  (0205,1910,"(  ) Ausente"                                           ,oFont8)
oPrint:Say  (0245,1910,"(  ) Nao existe numero indicado"                        ,oFont8)
oPrint:Say  (0285,1910,"(  ) Recusado"                                          ,oFont8)
oPrint:Say  (0325,1910,"(  ) Nao procurado"                                     ,oFont8)
oPrint:Say  (0365,1910,"(  ) Endereco insuficiente"                             ,oFont8)
oPrint:Say  (0405,1910,"(  ) Desconhecido"                                      ,oFont8)
oPrint:Say  (0445,1910,"(  ) Falecido"                                          ,oFont8)
oPrint:Say  (0485,1910,"(  ) Outros(anotar no verso)"                           ,oFont8)

For i := 100 to 2300 step 50
    oPrint:Line( 0590, i, 0590, i+30)
Next i

oPrint:Line (0710,100,0710,2300)
oPrint:Line (0710,550,0610, 550)
oPrint:Line (0710,800,0610, 800)
//
// LOGOTIPO
If File(aBmp)
    oPrint:SayBitmap( 0600,0100,aBmp,0175,0100 )
Else
    oPrint:Say  (0644,100,aDadosBanco[2],oFont15n   )  // [2]Nome do Banco
EndIf
//
oPrint:Say  (0618,569,"104-0",oFont24 )              // [1]Numero do Banco
oPrint:Say  (0644,820,CB_RN_NN[2],oFont14n)          // Linha Digitavel do Codigo de Barras   1934
//
oPrint:Line (0810,100,0810,2300 )
oPrint:Line (0910,100,0910,2300 )
oPrint:Line (0980,100,0980,2300 )
oPrint:Line (1050,100,1050,2300 )
//
oPrint:Line (0910,500,1050,500)
oPrint:Line (0980,750,1050,750)
oPrint:Line (0910,1000,1050,1000)
oPrint:Line (0910,1350,0980,1350)
oPrint:Line (0910,1550,1050,1550)
//
oPrint:Say  (0710,100 ,"Beneficiario"                                               ,oFont8)
oPrint:Say  (0750,100 ,Alltrim(aDadosEmp[1])+" "+SubStr(Alltrim(aDadosEmp[6]),2, 25),oFont6n) //Nome + CNPJ

oPrint:Say  (0710,1910,"Vencimento"                                                 ,oFont8)
oPrint:Say  (0750,2092,DTOC(aDadosTit[4])                                           ,oFont10)
//
oPrint:Say  (0810,100 ,"Endereco"                                                   ,oFont8)
oPrint:Say  (0850,100 ,Alltrim(SubStr(aDadosEmp[2],2, 50))+" "+Alltrim(aDadosEmp[3]),oFont6n) //Nome + CNPJ
//
oPrint:Say  (0810,1910,"Agencia/Codigo Beneficiario"                                ,oFont8)
cAgeConv := AllTrim(SEE->EE_AGENCIA) + '/' + substr(SEE->EE_CODEMP,1,6) + '-' + substr(SEE->EE_CODEMP,7,1)
oPrint:Say  (0850,2040,cAgeConv,oFont10)
//

cNrDocto := AllTrim(SE1->E1_PREFIXO) + '-'
cNrDocto += AllTrim(SE1->E1_NUM)

IF .Not. Empty(SE1->E1_PARCELA)
    cNrDocto += '/' + AllTrim(SE1->E1_PARCELA)
EndIF

oPrint:Say  (0910,100 ,"Data do Documento"                                          ,oFont8)
oPrint:Say  (0940,100 ,DTOC(aDadosTit[2])                                           ,oFont10) // Emissao do Titulo (E1_EMISSAO)
//
oPrint:Say  (0910,505 ,"Nro.Documento"                                              ,oFont8)
oPrint:Say  (0940,605 ,cNrDocto,oFont10) //Prefixo +Numero+Parcela
//
oPrint:Say  (0910,1005,"Especie Doc."                                               ,oFont8)
oPrint:Say  (0940,1050,aDadosTit[8]                                                 ,oFont10) //Tipo do Titulo
//
oPrint:Say  (0910,1355,"Aceite"                                                     ,oFont8)
oPrint:Say  (0940,1455,"N"                                                          ,oFont10)
//
oPrint:Say  (0910,1555,"Data do Processamento"                                      ,oFont8)
oPrint:Say  (0940,1655,DTOC(aDadosTit[3])                                           ,oFont10) // Data impressao

cNN := AllTrim(SEE->EE_CODCART) + '' + StrZero(Val(SE1->E1_NUMBCO),15) + '-' + u_fdigv()

oPrint:Say  (0910,1910,"Nosso Numero"                                               ,oFont8)
oPrint:Say  (0940,1960,cNN                                                          ,oFont10)
//
oPrint:Say  (0980,100 ,"Uso do Banco"                                               ,oFont8)
//
oPrint:Say  (0980,505 ,"Carteira"                                                   ,oFont8)
oPrint:Say  (1010,555 ,"RG"                                                         ,oFont10)
//
oPrint:Say  (0980,755 ,"Especie"                                                    ,oFont8)
oPrint:Say  (1010,805 ,"R$"                                                         ,oFont10)
//
oPrint:Say  (0980,1005,"Quantidade"                                                 ,oFont8)
oPrint:Say  (0980,1555,"Valor"                                                      ,oFont8)
//  
oPrint:Say  (0980,1910,"Valor do Documento"                                         ,oFont8)
oPrint:Say  (1010,2130,AllTrim(Transform(aDadosTit[5],"@E 999,999,999.99"))         ,oFont10)
//
oPrint:Say  (1050,100 ,"Instrucoes (Instrucoes de responsabilidade do Beneficiario. Qualquer duvida sobre este boleto, contate o Beneficiario)",oFont8)
oPrint:Say  (1100,100 ,aBolText[1],oFont8)
oPrint:Say  (1130,100 ,aBolText[2],oFont8)
oPrint:Say  (1160,100 ,aBolText[3],oFont8)

nJuros := getNewPar('ZZ_JURCEF',0.14)
nMulta := getNewPar('ZZ_MULCEF',2)

nJuros := SE1->(E1_SALDO + E1_ACRESC - E1_DECRESC) * (nJuros / 100)
cJuros := AllTrim(Transform(nJuros,"@E 999,999,999.99"))

nMulta := SE1->(E1_SALDO + E1_ACRESC - E1_DECRESC) * (nMulta / 100)
cMulta := AllTrim(Transform(nMulta,"@E 999,999,999.99"))

oPrint:Say  (1190,100 ,aBolText[4] + " " + DTOC(aDadosTit[4])+" cobrar R$ "+ AllTrim(cJuros) +" por dia de atraso e multa de R$ " + AllTrim(cMulta) ,oFont8)

fDocOrigem()

oPrint:Say  (1250,100 ,aBolText[6],oFont8)
_nCol := 270

oPrint:Say  (1280,100 ,aBolText[7],oFont8)
oPrint:Say  (1310,100 ,aBolText[8],oFont8)
oPrint:Say  (1340,100 ,aBolText[9],oFont8)

oPrint:Say  (1050,1910,"(-)Desconto/Abatimento"                             ,oFont8)
oPrint:Say  (1120,1910,"(-)Outras Deducoes"                                 ,oFont8)
oPrint:Say  (1190,1910,"(+)Mora/Multa/Juros"                                ,oFont8)
oPrint:Say  (1260,1910,"(+)Outros Acrecimos"                               ,oFont8)
oPrint:Say  (1330,1910,"(=)Valor Cobrado"                                   ,oFont8)

oPrint:Say  (1400,100 ,"Pagador"                                            ,oFont8)
oPrint:Say  (/*1430*/1400,400 ,aDatSacado[1]+" ("+aDatSacado[2]+")"                 ,oFont10)
oPrint:Say  (/*1483*/1453,400 ,aDatSacado[3]                                        ,oFont10)
oPrint:Say  (/*1536*/1506,400 ,aDatSacado[6]+"    "+aDatSacado[4]+" - "+aDatSacado[5],oFont10) // CEP+Cidade+Estado

if Len(Alltrim(aDatSacado[7])) == 14
    oPrint:Say  (/*1589*/1559,400 ,"C.N.P.J.: "+TRANSFORM(aDatSacado[7],"@R 99.999.999/9999-99"),oFont10) // CGC
else
    oPrint:Say  (/*1589*/1559,400 ,"C.P.F.: "+TRANSFORM(aDatSacado[7],"@R 999.999.999-99"),oFont10) // CPF
endif

oPrint:Say  (1589,1850,AllTrim(SEE->EE_CODCART) + '' + StrZero(Val(SE1->E1_NUMBCO),15) + '-' + u_fdigv()  ,oFont10)

oPrint:Say  (1605,100 ,"Sacador/Avalista"                                   ,oFont8)
oPrint:Say  (1645,1470,"Autenticacao Mecanica -"                            ,oFont10)
oPrint:Say  (1645,1900,"Recibo do Pagador"                                  ,oFont10)

oPrint:Line (0710,1900,1400,1900 )
oPrint:Line (1120,1900,1120,2300 )
oPrint:Line (1190,1900,1190,2300 )
oPrint:Line (1260,1900,1260,2300 )
oPrint:Line (1330,1900,1330,2300 )
oPrint:Line (1400,100 ,1400,2300 )
oPrint:Line (1640,100 ,1640,2300 )

For i := 100 to 2300 step 50
    oPrint:Line( 1890, i, 1890, i+30)                 // 1930 Impressao linha de corte tracejado
Next i

oPrint:Line (2030,100,2030,2300)                     //  2000
oPrint:Line (2030,550,1950, 550)                     //  2000 - 1900
oPrint:Line (2030,800,1950, 800)                     //  2000 - 1900

// LOGOTIPO
If File(aBmp)
    oPrint:SayBitmap( 1920,0100,aBmp,0175,0100 )
Else
    oPrint:Say  (1964,100,aDadosBanco[2],oFont15n ) // [2]Nome do Banco                     1934
EndIf

oPrint:Say  (1938,569,"104-0",oFont24 )             // [1]Numero do Banco                    1912
oPrint:Say  (1964,820,CB_RN_NN[2],oFont14n)         // Linha Digitavel do Codigo de Barras   1934

oPrint:Line (2130,100,2130,2300 )
oPrint:Line (2230,100,2230,2300 )
oPrint:Line (2300,100,2300,2300 )
oPrint:Line (2370,100,2370,2300 )
//
oPrint:Line (2230, 500,2370,500)
oPrint:Line (2300, 750,2370,750)
oPrint:Line (2230,1000,2370,1000)
oPrint:Line (2230,1350,2300,1350)
oPrint:Line (2230,1550,2370,1550)

oPrint:Say  (2030,100 ,"Local de Pagamento"                                                     ,oFont8)  
oPrint:Say  (2050,400 ,"PREFERENCIALMENTE NAS CASAS LOTERICAS ATE O VALOR LIMITE"               ,oFont9)
oPrint:Say  (2090,400 ,"SAC CAIXA: 0800 726 0101 (informações, reclamações, sugestões e elogios).",oFont9)
oPrint:Say  (2130,400 ,"Para pessoas com deficiência auditiva ou de fala: 0800 726 2492. Ouvidoria: 0800 725 7474. caixa.gov.br.", oFont9)

oPrint:Say  (2030,1910,"Vencimento"                                                             ,oFont8)
oPrint:Say  (2050,2092,DTOC(aDadosTit[4])                                                       ,oFont10)

oPrint:Say  (2130,100 ,"Beneficiario"                                                           ,oFont8)
oPrint:Say  (2170,100 ,Alltrim(aDadosEmp[1])+" "+SubStr(Alltrim(aDadosEmp[6]),2, 25)            ,oFont6n) //Nome + CNPJ

cAgeConv := AllTrim(SEE->EE_AGENCIA) + '/' + substr(SEE->EE_CODEMP,1,6) + '-' + substr(SEE->EE_CODEMP,7,1)

oPrint:Say  (2130,1910,"Agencia/Codigo Beneficiario"                                            ,oFont8)
oPrint:Say  (2170,2040,cAgeConv   ,oFont10)

oPrint:Say  (2230,100 ,"Data do Documento"                                                      ,oFont8)
oPrint:Say  (2260,100 ,DTOC(aDadosTit[2])                                                       ,oFont10) // Emissao do Titulo (E1_EMISSAO)

cNrDocto := AllTrim(SE1->E1_PREFIXO) + '-'
cNrDocto += AllTrim(SE1->E1_NUM)

IF .Not. Empty(SE1->E1_PARCELA)
    cNrDocto += '/' + AllTrim(SE1->E1_PARCELA)
EndIF    

oPrint:Say  (2230,505 ,"Nro.Documento"                                                          ,oFont8)
oPrint:Say  (2260,605 ,cNrDocto,oFont10) //Prefixo +Numero+Parcela

oPrint:Say  (2230,1005,"Especie Doc."                                                           ,oFont8)
oPrint:Say  (2260,1050,aDadosTit[8]                                                             ,oFont10) //Tipo do Titulo

oPrint:Say  (2230,1355,"Aceite"                                                                 ,oFont8)  // 2200
oPrint:Say  (2260,1455,"N"                                                                      ,oFont10) // 2230

oPrint:Say  (2230,1555,"Data do Processamento"                                                  ,oFont8)  // 2200
oPrint:Say  (2260,1655,DTOC(aDadosTit[3])                                                       ,oFont10) // Data impressao  2230

cNN := AllTrim(SEE->EE_CODCART) + '' + StrZero(Val(SE1->E1_NUMBCO),15) + '-' + u_fdigv()

oPrint:Say  (2230,1910,"Nosso Numero"                                                           ,oFont8)  // 2200
oPrint:Say  (2260,1960,cNN                                                                      ,oFont10) // 2230

oPrint:Say  (2300,100 ,"Uso do Banco"                                                           ,oFont8)  // 2270

oPrint:Say  (2300,505 ,"Carteira"                                                               ,oFont8)  // 2270
oPrint:Say  (2330,555 ,"RG"                                                                     ,oFont10) // 2300

oPrint:Say  (2300,755 ,"Especie"                                                                ,oFont8)  // 2270
oPrint:Say  (2330,805 ,"R$"                                                                     ,oFont10) // 2300

oPrint:Say  (2300,1005,"Quantidade"                                                             ,oFont8)  // 2270
oPrint:Say  (2300,1555,"Valor"                                                                  ,oFont8)  // 2270

oPrint:Say  (2300,1910,"Valor do Documento"                                                     ,oFont8)  // 2270
oPrint:Say  (2330,2130,AllTrim(Transform(aDadosTit[5],"@E 999,999,999.99"))                     ,oFont10) // 2300

oPrint:Say  (2370,100 ,"Instrucoes (Instrucoes de responsabilidade do Beneficiario. Qualquer duvida sobre este boleto, contate o Beneficiario)",oFont8) // 2340
oPrint:Say  (2420,100 ,aBolText[1],oFont8)
oPrint:Say  (2450,100 ,aBolText[2],oFont8)
oPrint:Say  (2480,100 ,aBolText[3],oFont8)

nJuros := getNewPar('ZZ_JURCEF',0.14)
nMulta := getNewPar('ZZ_MULCEF',2)

nJuros := SE1->(E1_SALDO + E1_ACRESC - E1_DECRESC) * (nJuros / 100)
cJuros := Transform(nJuros,"@E 999,999,999.99")

nMulta := SE1->(E1_SALDO + E1_ACRESC - E1_DECRESC) * (nMulta / 100)
cMulta := Transform(nMulta,"@E 999,999,999.99")

oPrint:Say  (2510,100 ,aBolText[4]+" "+DTOC(aDadosTit[4])+" cobrar R$ "+ AllTrim(cJuros) +" por dia de atraso e multa de R$ " + AllTrim(cMulta)  ,oFont8)

oPrint:Say  (2570,100 ,aBolText[6],oFont8)
_nCol := 270

oPrint:Say  (2600,100 ,aBolText[7],oFont8)
oPrint:Say  (2630,100 ,aBolText[8],oFont8)
oPrint:Say  (2660,100 ,aBolText[9],oFont8)

oPrint:Say  (2370,1910,"(-)Desconto/Abatimento"                         ,oFont8)  //  2340
oPrint:Say  (2440,1910,"(-)Outras Deducoes"                             ,oFont8)  //  3410
oPrint:Say  (2510,1910,"(+)Mora/Multa/Juros"                            ,oFont8)  //  2480
oPrint:Say  (2580,1910,"(+)Outros Acrecimos"                           ,oFont8)  //  2550
oPrint:Say  (2650,1910,"(=)Valor Cobrado"                               ,oFont8)  //  2620

oPrint:Say  (2720,100 ,"Pagador"                                        ,oFont8)
oPrint:Say  (/*2750*/2720,400 ,aDatSacado[1]+" ("+aDatSacado[2]+")"             ,oFont10)
oPrint:Say  (/*2803*/2773,400 ,aDatSacado[3]                                    ,oFont10)       // 2773
oPrint:Say  (/*2856*/2826,400 ,aDatSacado[6]+"    "+aDatSacado[4]+" - "+aDatSacado[5],oFont10) // CEP+Cidade+Estado  2826

IF LEN(Alltrim(aDatSacado[7])) == 14
    oPrint:Say  (/*2909*/2879,400 ,"C.N.P.J.: "+TRANSFORM(aDatSacado[7],"@R 99.999.999/9999-99"),oFont10) // CGC        2879
ELSE
    oPrint:Say  (/*2909*/2879,400 ,"C.P.F.: "+TRANSFORM(aDatSacado[7],"@R 999.999.999-99"),oFont10) // CPF        2879
ENDIF

oPrint:Say  (2909,1850,AllTrim(SEE->EE_CODCART) + '' + StrZero(Val(SE1->E1_NUMBCO),15) + '-' + u_fdigv() ,oFont10)         //  2879

oPrint:Say  (2925,100 ,"Sacador/Avalista"                               ,oFont8)
oPrint:Say  (2965,1470,"Autenticacao Mecanica -"                        ,oFont10)
oPrint:Say  (2965,1900,"Ficha de Compensacao"                           ,oFont10)      // 2935 + 280      = 3215

oPrint:Line (2030,1900,2720,1900 )
oPrint:Line (2440,1900,2440,2300 )
oPrint:Line (2510,1900,2510,2300 )
oPrint:Line (2580,1900,2580,2300 )
oPrint:Line (2650,1900,2650,2300 )
oPrint:Line (2720,100 ,2720,2300 )

oPrint:Line (2960,100 ,2960,2300 )   

MsBar("INT25"  ,nCB1Linha,nCBColuna,CB_RN_NN[1]  ,oPrint,.F.,,,nCBLargura,nCBAltura,,,,.F.)  //impressao do codigo de barras
MsBar("INT25"  ,nCB2Linha,nCBColuna,CB_RN_NN[1]  ,oPrint,.F.,,,nCBLargura,nCBAltura,,,,.F.)  //impressao do codigo de barras

DbSelectArea("SE1")

oPrint:EndPage() // Finaliza a Pagina

Return Nil

//
Static Function ValidPerg()
//
Local J
Local I
PRIVATE APERG := {},AALIASSX1:=GETAREA()
//
/*/      "X1_GRUPO"         ,01
         "X1_ORDEM"         ,02 
         "X1_PERGUNT"       ,03
         "X1_PERSPA"        ,04
         "X1_PERENG"        ,05
         "X1_VARIAVL"       ,06
         "X1_TIPO"          ,07
         "X1_TAMANHO"       ,08
         "X1_DECIMAL"       ,09
         "X1_PRESEL"        ,10
         "X1_GSC"           ,11
         "X1_VALID"         ,12
         "X1_VAR01"         ,13
         "X1_DEF01"         ,14
         "X1_DEFSPA1"       ,15
         "X1_DEFENG1"       ,16
         "X1_CNT01"         ,17
         "X1_VAR02"         ,18
         "X1_DEF02"         ,19
         "X1_DEFSPA2"       ,20
         "X1_DEFENG2"       ,21
         "X1_CNT02"         ,22
         "X1_VAR03"         ,23
         "X1_DEF03"         ,24
         "X1_DEFSPA3"       ,25
         "X1_DEFENG3"       ,26
         "X1_CNT03"         ,27
         "X1_VAR04"         ,28
         "X1_DEF04"         ,29
         "X1_DEFSPA4"       ,30
         "X1_DEFENG4"       ,31
         "X1_CNT04"         ,32
         "X1_VAR05"         ,33
         "X1_DEF05"         ,34
         "X1_DEFSPA5"       ,35
         "X1_DEFENG5"       ,36
         "X1_CNT05"         ,37
         "X1_F3"            ,38
         "X1_PYME"          ,39
         "X1_GRPSXG"        ,40
         "X1_HELP"           41
/*/
//
AADD(APERG,{CPERG  ,"01" ,"Prefixo?"        ,"Prefixo?"      ,"Prefixo?"        ,"mv_ch1"   ,"C"    ,3  ,0  ,0  ,"G","" ,"mv_par01" ,"" ,"" ,"" ,"",""          ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,"SE1"      ,"S"        ,""             ,""})
AADD(APERG,{CPERG  ,"02" ,"Numero?"         ,"Numero?"       ,"Numero?"         ,"mv_ch2"   ,"C"    ,9  ,0  ,0  ,"G","" ,"mv_par02" ,"" ,"" ,"" ,"",""          ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,"S"        ,""             ,""})
AADD(APERG,{CPERG  ,"03" ,"Da Parcela?"     ,"Da Parcela?"   ,"Da Parcela?"     ,"mv_ch3"   ,"C"    ,2  ,0  ,0  ,"G","" ,"mv_par03" ,"" ,"" ,"" ,"",""          ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,"S"        ,""             ,""})
AADD(APERG,{CPERG  ,"04" ,"Ate a Parcela?"  ,"Ate a Parcela?","Ate a Parcela?"  ,"mv_ch4"   ,"C"    ,2  ,0  ,0  ,"G","" ,"mv_par04" ,"" ,"" ,"" ,"",""          ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,"S"        ,""             ,""})
AADD(APERG,{CPERG  ,"05" ,"Banco?"          ,"Banco?"        ,"Banco?"          ,"mv_ch5"   ,"C"    ,3  ,0  ,0  ,"G","" ,"mv_par05" ,"" ,"" ,"" ,"",""          ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,"SA6"      ,"S"        ,""             ,""})
AADD(APERG,{CPERG  ,"06" ,"Agencia?"        ,"Agencia?"      ,"Agencia?"        ,"mv_ch6"   ,"C"    ,5  ,0  ,0  ,"G","" ,"mv_par06" ,"" ,"" ,"" ,"",""          ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,"S"        ,""             ,""})
AADD(APERG,{CPERG  ,"07" ,"Conta?"          ,"Conta?"        ,"Conta?"          ,"mv_ch7"   ,"C"    ,10 ,0  ,0  ,"G","" ,"mv_par07" ,"" ,"" ,"" ,"",""          ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,"S"        ,""             ,""})
AADD(APERG,{CPERG  ,"08" ,"Sub. Conta?"     ,"Sub. Conta?"   ,"Sub. Conta?"     ,"mv_ch8"   ,"C"    ,3  ,0  ,0  ,"G","" ,"mv_par08" ,"" ,"" ,"" ,"",""          ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,""         ,""             ,""             ,""         ,""         ,"S"        ,""             ,""})
//
DBSELECTAREA("SX1")
DBSETORDER(1)

IF DBSEEK(cPerg)
    Return .F.
EndIF
    
//
FOR I := 1 TO LEN(APERG)
    IF  !DBSEEK(CPERG + APERG[I,2])
        RECLOCK("SX1",.T.)
        FOR J := 1 TO FCOUNT()
            IF  j <= LEN(APERG[I])
                FIELDPUT(J,APERG[I,J])
            ENDIF
        NEXT
        MSUNLOCK()
    ENDIF
NEXT
RESTAREA(AALIASSX1)
//
RETURN()

STATIC FUNCTION CRIA_MV()
//
dbSelectArea("SX6")
dbSetOrder(1)
//
If !dbSeek(cFilant+"PV_BOL_LI1")
    RecLock("SX6",.T.)
    SX6->X6_FIL     := cFilant
    SX6->X6_VAR     := "PV_BOL_LI1"
    SX6->X6_TIPO    := "N"
    SX6->X6_DESCRIC := "NUMERO DA PRIMEIRA LINHA EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DSCSPA  := "NUMERO DA PRIMEIRA LINHA EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DSCENG  := "NUMERO DA PRIMEIRA LINHA EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DESC1   := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DSCSPA1 := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DSCENG1 := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DESC2   := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_DSCSPA2 := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_DSCENG2 := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_CONTEUD := "14.5"
    SX6->X6_CONTSPA := "14.5"
    SX6->X6_CONTENG := "14.5"
    SX6->X6_PROPRI  := "U"
    SX6->X6_PYME    := ""
    MsUnLock()
Endif
//
If !dbSeek(cFilant+"PV_BOL_LI2")
    RecLock("SX6",.T.)
    SX6->X6_FIL     := cFilant
    SX6->X6_VAR     := "PV_BOL_LI2"
    SX6->X6_TIPO    := "N"
    SX6->X6_DESCRIC := "NUMERO DA SEGUNDA LINHA EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DSCSPA  := "NUMERO DA SEGUNDA LINHA EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DSCENG  := "NUMERO DA SEGUNDA LINHA EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DESC1   := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DSCSPA1 := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DSCENG1 := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DESC2   := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_DSCSPA2 := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_DSCENG2 := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_CONTEUD := "26.1"
    SX6->X6_CONTSPA := "26.1"
    SX6->X6_CONTENG := "26.1"
    SX6->X6_PROPRI  := "U"
    SX6->X6_PYME    := ""
    MsUnLock()
Endif
//
If !dbSeek(cFilant+"PV_BOL_COL")
    RecLock("SX6",.T.)
    SX6->X6_FIL     := cFilant
    SX6->X6_VAR     := "PV_BOL_COL"
    SX6->X6_TIPO    := "N"
    SX6->X6_DESCRIC := "NUMERO DA PRIMEIRA COLUNA EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DSCSPA  := "NUMERO DA PRIMEIRA COLUNA EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DSCENG  := "NUMERO DA PRIMEIRA COLUNA EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DESC1   := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DSCSPA1 := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DSCENG1 := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DESC2   := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_DSCSPA2 := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_DSCENG2 := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_CONTEUD := "1.3"
    SX6->X6_CONTSPA := "1.3"
    SX6->X6_CONTENG := "1.3"
    SX6->X6_PROPRI  := "U"
    SX6->X6_PYME    := ""
    MsUnLock()
Endif
//
If !dbSeek(cFilant+"PV_BOL_LAR")
    RecLock("SX6",.T.)
    SX6->X6_FIL     := cFilant
    SX6->X6_VAR     := "PV_BOL_LAR"
    SX6->X6_TIPO    := "N"
    SX6->X6_DESCRIC := "TAMANHO DO CODIGO EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DSCSPA  := "TAMANHO DO CODIGO EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DSCENG  := "TAMANHO DO CODIGO EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DESC1   := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DSCSPA1 := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DSCENG1 := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DESC2   := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_DSCSPA2 := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_DSCENG2 := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_CONTEUD := "0.0280"
    SX6->X6_CONTSPA := "0.0280"
    SX6->X6_CONTENG := "0.0280"
    SX6->X6_PROPRI  := "U"
    SX6->X6_PYME    := ""
    MsUnLock()
Endif
//
If !dbSeek(cFilant+"PV_BOL_ALT")
    RecLock("SX6",.T.)
    SX6->X6_FIL     := cFilant
    SX6->X6_VAR     := "PV_BOL_ALT"
    SX6->X6_TIPO    := "N"
    SX6->X6_DESCRIC := "ALTURA DO CODIGO EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DSCSPA  := "ALTURA DO CODIGO EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DSCENG  := "ALTURA DO CODIGO EM (CM) PARA IMPRESSAO DO "
    SX6->X6_DESC1   := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DSCSPA1 := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DSCENG1 := "CODIGO DE BARRAS (PODENDO VARIAR CONFORME DRIVER "
    SX6->X6_DESC2   := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_DSCSPA2 := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_DSCENG2 := "DA IMPRESSORA) - A SER USADO NO BOLETO ITAU."
    SX6->X6_CONTEUD := "1.40"
    SX6->X6_CONTSPA := "1.40"
    SX6->X6_CONTENG := "1.40"
    SX6->X6_PROPRI  := "U"
    SX6->X6_PYME    := ""
    MsUnLock()
Endif
//
RETURN()     

Static Function fDocOrigem()
Local cQry     := ""
Local nTotRegs := 0
aDocOrigem := {}
cQry := ""
cQry := "SELECT COUNT(E1_NUM) AS TOTREGS "
cQry += "FROM "+RetSqlName("SE1")+" "
cQry += "WHERE D_E_L_E_T_ = ' ' AND"
cQry += "      E1_FILIAL  = '"+xFilial("SE1")+"'            AND "
cQry += "      E1_FATURA  = '"+Substr(aDadosTit[1],1,9)+"' "
TcQuery cQry New Alias "X"
nTotRegs := X->TOTREGS
X->(dbCloseArea())

If nTotRegs > 0
    cQry := ""
    cQry := "SELECT * "
    cQry += "FROM "+RetSqlName("SE1")+" "
    cQry += "WHERE D_E_L_E_T_ = ' ' AND "
    cQry += "      E1_FILIAL  = '"+xFilial("SE1")+"'            AND "
    cQry += "      E1_FATURA  = '"+Substr(aDadosTit[1],1,9)+"' "
    TcQuery cQry New Alias "QSE1"
    
    While !Eof()
        aAdd(aDocOrigem,QSE1->E1_PREFIXO+"-"+QSE1->E1_NUM)
        QSE1->(dbSkip())
        Loop
    EndDo
Else
    aAdd(aDocOrigem,aDadosTit[7]+If(Empty(aDadosTit[7]),"","-")+Substr(aDadosTit[1],1,9)) 
    aAdd(aDocOrigem,"ZZZZZZZZZ")
Endif

Return(aDocOrigem)

Static Function SelTitulos(_cFilTit)

    Local aTitulos[0]
    Local aCampos[0]
    Local aStru[0]
    Local cAliasSQL := ''
    Local cAliasTrb := ''
    Local cArqTrb := ''
    Local cMarca := 'KW'
    Local nOpc := 0
    Local oDlg
    Local oMark
    Local bBarra

	//-- cria o array com os dados dos campos da tela de marcacao
	aadd(aStru, {"Mark"				,"C",02							, 0,})
	aadd(aStru, {"Prefixo"			,"C",TamSX3("E1_PREFIXO")[1]	, 0,})
	aadd(aStru, {"Numero"			,"C",TamSX3("E1_NUM"	)[1]	, 0,})
	aadd(aStru, {"Parcela"		    ,"C",TamSX3("E1_PARCELA")[1]	, 0,})
    aadd(aStru, {"Tipo"             ,"C",TamSX3("E1_TIPO"   )[1]    , 0,})
	aadd(aStru, {"Valor"			,"N",TamSX3("E1_VALOR"  )[1]	, 4,})
	aadd(aStru, {"Cliente"			,"C",TamSX3("E1_NOMCLI"	)[1]	, 0,})
	aadd(aStru, {"Emissao"			,"D",08	                        , 0,})
	aadd(aStru, {"Vencimento"		,"D",08							, 0,})
	aadd(aStru, {"Registro"			,"N",15							, 0,})

	//-- definicao de campos a serem exibidos da tela
	aadd(aCampos, {"Mark"			,,""						,"@! "	})
	aadd(aCampos, {"Prefixo"	    ,,"Prefixo"					,"@! "	})
	aadd(aCampos, {"Numero"		    ,,"Numero"				    ,"@! "	})
	aadd(aCampos, {"Parcela"		,,"Parcela"					,"@! "	})
    aadd(aCampos, {"Tipo"           ,,"Tipo"                    ,"@! "  })
	aadd(aCampos, {"Valor"			,,"Valor"					,"@E 999,999,999,999.9999"	})
	aadd(aCampos, {"Cliente"		,,"Cliente"				    ,"@! "	})
	aadd(aCampos, {"Emissao"		,,"Emissao"					,""	})
	aadd(aCampos, {"Vencimento"		,,"Vencimento"			    ,""  	})
	aadd(aCampos, {"Registro"		,,"Registro"				,"@9"	}) 

	cArqTrb 	:= CriaTrab(aStru,.T.)
	cAliasTrb	:= cArqTrb

    dbUseArea(.T.,,cArqTrb,cArqTrb,.T.)

    cAliasSQL 	:= GetNextAlias()

    BeginSQL Alias cAliasSQL
    
        COLUMN E1_EMISSAO AS Date
        COLUMN E1_VENCREA AS Date

        SELECT * FROM %Table:SE1% SE1
        WHERE SE1.%notdel%
        AND E1_FILIAL = %Exp:_cFilTit%
        AND E1_PREFIXO = %Exp:MV_PAR01%
        AND E1_NUM = %Exp:MV_PAR02%
        AND E1_PARCELA BETWEEN %Exp:MV_PAR03% AND %Exp:MV_PAR04%
        AND E1_TIPO IN ('NF','DP','BOL','FT')
        AND E1_SALDO > 0

    EndSQL     

    While .Not. (cAliasSQL)->(eof())
            
            Reclock(cAliasTrb,.T.)

                (cAliasTrb)->Mark := cMarca
                (cAliasTrb)->Prefixo := (cAliasSQL)->E1_PREFIXO
                (cAliasTrb)->Numero := (cAliasSQL)->E1_NUM
                (cAliasTrb)->Parcela := (cAliasSQL)->E1_PARCELA
                (cAliasTrb)->Tipo := (cAliasSQL)->E1_TIPO
                (cAliasTrb)->Valor := (cAliasSQL)->(E1_SALDO - E1_DECRESC + E1_ACRESC)
                (cAliasTrb)->Cliente := (cAliasSQL)->E1_NOMCLI
                (cAliasTrb)->Emissao := (cAliasSQL)->E1_EMISSAO
                (cAliasTrb)->Vencimento := (cAliasSQL)->E1_VENCREA
                (cAliasTrb)->Registro := (cAliasSQL)->R_E_C_N_O_

            (cAliasTrb)->(msunlock())

        (cAliasSQL)->(dbSkip())

    Enddo   

    (cAliasTrb)->(dbGoTop())

	oDlg	:= TDIALOG():New(0,0,400,1150,'Selecao de Parcelas',,,,,CLR_BLACK,CLR_WHITE,,,.T.)
	oMark	:= MSSELECT():New(cAliasTrb,"Mark","",aCampos,.F.,@cMarca,{40,10,190,565})
	bBarra	:= {|| EnchoiceBar(oDlg,{||nOpc := 1, oDlg:End()},{||nOpc := 0, oDlg:End()})}

	oDlg:Activate(,,,.T.,,,bBarra)

	IF nOpc <> 1

		(cArqTrb)->(dbCloseArea())

		IF File(cArqTrb + GetDBExtension())
			FErase('/system/' + cArqTrb + GetDBExtension())
		EndIF

		IF File(cArqTrb + OrdBagExt())
			FErase(cArqTrb + OrdBagExt())
		EndIF

		Return {}

	EndIF

	While .Not. (cAliasTrb)->(eof())

		IF Empty((cAliasTrb)->Mark)
			(cAliasTrb)->(dbSkip())
			Loop
		EndIF

		aadd(aTitulos,(cAliasTrb)->Registro)
		(cAliasTrb)->(dbSkip())

	Enddo  

	(cArqTrb)->(dbCloseArea())

	IF File(cArqTrb + GetDBExtension())
		FErase('/system/' + cArqTrb + GetDBExtension())
	EndIF

	IF File(cArqTrb + OrdBagExt())
		FErase(cArqTrb + OrdBagExt())
	EndIF                

Return aTitulos

/*/
Static Function codbarras

    Local nValor    := SE1->(E1_SALDO - E1_DECRESC + E1_ACRESC)
    Local nVlrAbat  := SomaAbat(SE1->E1_PREFIXO,SE1->E1_NUM,SE1->E1_PARCELA,"R",1,,SE1->E1_CLIENTE,SE1->E1_LOJA)
    Local cBarras   := ''
    Local cLinhaD   := ''
    Local cValor    := strzero(int((nValor - nVlrAbat) * 100),10) 
    Local cFator    := IF(Empty(SE1->E1_VENCREA),"0000",StrZero((SE1->E1_VENCREA - CTOD("03/07/2000"))+1000,4))
    Local cData     := ''
    Local cCampoL   := ''
    Local cCampo1   := ''
    Local cCampo2   := ''
    Local cCampo3   := ''
    Local cCampo4   := ''
    Local cCampo5   := ''
    Local cDv       := ''
    Local cNumBco   := AllTrim(SEE->EE_CODCART) + AllTrim(SE1->E1_NUMBCO)
    Local x,y,nSoma

//  cData           := '1049'
//  cData           += cFator
//  cData           += cValor
    cCampoL         := Substr(SEE->EE_CODEMP,1,6)
    cCampoL         += Substr(SEE->EE_CODEMP,7,1)
    cCampoL         += Substr(cNumBco,3,3)
    cCampoL         += Substr(cNumBco,1,1)
    cCampoL         += Substr(cNumBco,6,3)
    cCampoL         += Substr(cNumBco,2,1)
    cCampoL         += Substr(cNumBco,9)
    cDvLivre        := ''

    y := 2
    nSoma := 0

    For x := Len(cCampoL) To 1 Step -1
        nSoma += Val(Substr(cCampoL,x,1)) * y
        y++
        y := IIF(y > 9,2,y)
    Next

    IF nSoma > 11
        nSoma := nSoma % 11
    EndIF

    nDvLivre        := 11 - nSoma
    cDvLivre        := IIF(nDvLivre > 9,'0',cValToChar(nDvLivre))

    cData           := '1049' + cFator + cValor + cCampoL + cDvLivre
    cDvGeral        := dvgeral(cData)
    cBarras         := Substr(cData,1,4) + cDv + Substr(cData,5)

    cCampo1         := '1049' + Substr(cCampoL,1,5)
    cCampo1         := cCampo1 + dvcampo(cCampo1)
    cCampo1         := Substr(cCampo1,1,5) + '.' + Substr(cCampo1,6,5)

    cCampo2         := Substr(cCampoL,6,10)
    cCampo2         := cCampo2 + dvcampo(cCampo2)
    cCampo2         := Substr(cCampo2,1,5) + '.' + Substr(cCampo2,6)

    cCampo3         := Substr(cCampoL,16,10)
    cCampo3         := cCampo3 + dvcampo(cCampo3)
    cCampo3         := Substr(cCampo3,1,5) + '.' + Substr(cCampo3,6)

    cCampo4         := cDvGeral

    cCampo5         := cFator + StrZero(((nValor - nVlrAbat) * 100),14-Len(cFator))

    cLinhaD         := cCampo1 + ' ' + cCampo2 + ' ' + cCampo3 + ' ' + cCampo4 + ' ' + cCampo5

Return {cBarras,cLinhaD}

Static Function dvcampo(cdata)

    Local x,y
    Local cDv := ''
    Local nSoma := 0
    Local nResto := 0
    Local nAux

    y := 2

    For x := Len(cData) To 1 Step -1

        nAux := Val(Substr(cData,x,1)) * y
        
        IF nAux > 9
            cAux := cValToChar(nAux)
            nAux := Val(Substr(cAux,1,1)) + Val(Substr(cAux,2,1))
        EndIF

        nSoma += nAux

        y := IIF(y = 2,1,2)

    Next

    IF nSoma < 10
        cDv := cValToChar(10 - nSoma)
    Else   
        nResto := nSoma % 10
        nAux := IIF(nResto = 0,0,10 - nResto)
        cDv := cValToChar(nAux)
    EndIF

Return cDv

Static Function dvgeral(cData)

    Local x,y := 2
    Local cDig := ''
    Local n := 0


    For x := Len(cData) To 1 Step -1
        n += (Val(Substr(cData,x,1)) * y++)
        IF y > 9
            y := 2
        EndIF    
    Next 

    IF (11 - (n % 11)) <= 1 .Or. (11 - (n % 11)) > 9
        Return '1'
    Else
        Return cValToChar(11 - (n % 11))
    EndIF  

Return cDig

Static Function dvNumbco

    Local cDV       := '0'
    Local cNossoNum := StrZero(Val(SE1->E1_NUMBCO),15)
    Local cNumBco   := AllTrim(SEE->EE_CODCART) + cNossoNum
    Local x,y       := 2
    Local nSoma     := 0
    Local nRes      := 0

    For x := Len(cNumBco) To 1 Step - 1

        nSoma += (Val(Substr(cNumBco,x,1)) * y)
        y--
        y := IIF(y < 2,9,y)

    Next

    nRes := nSoma%11
    nRes := 11 - nRes
    nRes := IIF(nRes > 9,0,nRes)
    cDV := IIF(nRes > 9,'0',cValToChar(nRes))

Return {cDV,modulo11(cNumBco)}/*/
